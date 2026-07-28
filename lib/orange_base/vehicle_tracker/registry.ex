defmodule OrangeBase.VehicleTracker.Registry do
  @moduledoc "Tenant-scoped vehicle registry, assignments, devices and documents."

  import Ecto.Query, warn: false

  alias OrangeBase.Repo
  alias OrangeBase.Accounts.User
  alias OrangeBase.Common.SoftDelete
  alias OrangeBase.Core.{Pagination, Search}

  alias OrangeBase.VehicleTracker.{
    VehicleType,
    Vehicle,
    PersonAssignment,
    Device,
    Document
  }

  @vehicle_search_fields [:registration_number, :display_name, :make, :model, :chassis_number]

  # Vehicle types

  def list_vehicle_types(params \\ %{}) do
    VehicleType
    |> maybe_active(params["active"])
    |> Search.search(params["q"], [:code, :name, :category])
    |> order_by([t], asc: t.name)
    |> Pagination.paginate(params)
  end

  def get_vehicle_type!(id), do: Repo.get!(VehicleType, id)

  def create_vehicle_type(attrs, current_user) do
    %VehicleType{}
    |> VehicleType.changeset(actor_attrs(attrs, current_user, true))
    |> Repo.insert(prefix: Repo.current_tenant())
  end

  def update_vehicle_type(%VehicleType{} = type, attrs, current_user) do
    type
    |> VehicleType.changeset(actor_attrs(attrs, current_user, false))
    |> Repo.update(prefix: Repo.current_tenant())
  end

  # Vehicles

  def list_vehicles(params \\ %{}) do
    result =
      Vehicle
      |> SoftDelete.active()
      |> Search.search(params["q"], @vehicle_search_fields)
      |> filter_vehicle_status(params["status"])
      |> filter_vehicle_type(params["vehicle_type_id"])
      |> order_by([v], desc: v.inserted_at)
      |> Pagination.paginate(params)

    %{result | data: Repo.preload(result.data, [:vehicle_type, :current_location])}
  end

  def list_deleted_vehicles(params \\ %{}) do
    result =
      Vehicle
      |> SoftDelete.deleted()
      |> order_by([v], desc: v.deleted_at)
      |> Pagination.paginate(params)

    %{result | data: Repo.preload(result.data, [:vehicle_type])}
  end

  def get_vehicle!(id) do
    Vehicle
    |> SoftDelete.active()
    |> Repo.get!(id)
    |> Repo.preload([:vehicle_type, :current_location])
  end

  def get_deleted_vehicle!(id) do
    Vehicle
    |> SoftDelete.deleted()
    |> Repo.get!(id)
    |> Repo.preload(:vehicle_type)
  end

  def create_vehicle(attrs, current_user) do
    %Vehicle{}
    |> Vehicle.changeset(actor_attrs(attrs, current_user, true))
    |> Repo.insert(prefix: Repo.current_tenant())
    |> preload_ok([:vehicle_type, :current_location])
  end

  def update_vehicle(%Vehicle{} = vehicle, attrs, current_user) do
    vehicle
    |> Vehicle.changeset(actor_attrs(attrs, current_user, false))
    |> Repo.update(prefix: Repo.current_tenant())
    |> preload_ok([:vehicle_type, :current_location])
  end

  def delete_vehicle(%Vehicle{} = vehicle, current_user) do
    vehicle
    |> SoftDelete.soft_delete_changeset(current_user)
    |> Repo.update(prefix: Repo.current_tenant())
  end

  def restore_vehicle(%Vehicle{} = vehicle, current_user) do
    vehicle
    |> SoftDelete.restore_changeset()
    |> Ecto.Changeset.put_change(:updated_by_id, current_user.id)
    |> Repo.update(prefix: Repo.current_tenant())
    |> preload_ok([:vehicle_type])
  end

  # Personnel assignments

  def list_person_assignments(vehicle_id) do
    PersonAssignment
    |> where([a], a.vehicle_id == ^vehicle_id)
    |> order_by([a], desc: a.valid_from, desc: a.id)
    |> Repo.all()
  end

  def create_person_assignment(%Vehicle{} = vehicle, attrs, current_user) do
    attrs =
      attrs
      |> stringify_keys()
      |> Map.put("vehicle_id", vehicle.id)
      |> Map.put_new("valid_from", Date.utc_today())
      |> Map.put_new("status", "active")
      |> actor_attrs(current_user, true)

    user_id = attrs["user_id"]
    role = attrs["assignment_role"]

    with {:ok, _user} <- validate_tenant_user(user_id, current_user.tenant_id) do
      Repo.transaction(fn ->
        if truthy?(attrs["is_primary"]) and is_binary(role) and role != "" do
          from(a in PersonAssignment,
            where:
              a.vehicle_id == ^vehicle.id and
                a.assignment_role == ^normalize_code(role) and
                a.status == "active" and
                a.is_primary == true and
                is_nil(a.valid_until)
          )
          |> Repo.update_all(
            set: [
              status: "ended",
              valid_until: Date.utc_today(),
              updated_by_id: current_user.id,
              updated_at: DateTime.utc_now(:second)
            ]
          )
        end

        case %PersonAssignment{}
             |> PersonAssignment.changeset(attrs)
             |> Repo.insert(prefix: Repo.current_tenant()) do
          {:ok, assignment} -> assignment
          {:error, changeset} -> Repo.rollback(changeset)
        end
      end)
      |> unwrap_transaction()
    end
  end

  def end_person_assignment(%Vehicle{} = vehicle, assignment_id, current_user) do
    assignment =
      PersonAssignment
      |> where([a], a.vehicle_id == ^vehicle.id)
      |> Repo.get!(assignment_id)

    assignment
    |> PersonAssignment.changeset(%{
      "status" => "ended",
      "valid_until" => Date.utc_today(),
      "updated_by_id" => current_user.id
    })
    |> Repo.update(prefix: Repo.current_tenant())
  end

  # Devices

  def list_devices(vehicle_id) do
    Device
    |> where([d], d.vehicle_id == ^vehicle_id)
    |> order_by([d], desc: d.inserted_at)
    |> Repo.all()
  end

  @doc "Creates a device and returns its plain API token once."
  def create_device(%Vehicle{} = vehicle, attrs, current_user) do
    token = generate_token()

    attrs =
      attrs
      |> stringify_keys()
      |> Map.put("vehicle_id", vehicle.id)
      |> Map.put_new("device_uid", generate_device_uid())
      |> Map.put_new("installed_at", DateTime.utc_now(:second))
      |> Map.put("token_hash", hash_token(token))
      |> actor_attrs(current_user, true)

    case %Device{}
         |> Device.changeset(attrs)
         |> Repo.insert(prefix: Repo.current_tenant()) do
      {:ok, device} -> {:ok, device, token}
      {:error, changeset} -> {:error, changeset}
    end
  end

  def update_device(%Vehicle{} = vehicle, id, attrs, current_user) do
    device = get_vehicle_device!(vehicle.id, id)

    attrs =
      attrs
      |> stringify_keys()
      |> Map.drop(["token_hash", "device_uid", "vehicle_id"])
      |> actor_attrs(current_user, false)

    device
    |> Device.changeset(attrs)
    |> Repo.update(prefix: Repo.current_tenant())
  end

  @doc "Rotates a device token and returns the new plain token once."
  def rotate_device_token(%Vehicle{} = vehicle, id, current_user) do
    device = get_vehicle_device!(vehicle.id, id)
    token = generate_token()

    case device
         |> Device.changeset(%{
           "token_hash" => hash_token(token),
           "updated_by_id" => current_user.id
         })
         |> Repo.update(prefix: Repo.current_tenant()) do
      {:ok, device} -> {:ok, device, token}
      {:error, changeset} -> {:error, changeset}
    end
  end

  def remove_device(%Vehicle{} = vehicle, id, current_user) do
    update_device(
      vehicle,
      id,
      %{
        "status" => "removed",
        "removed_at" => DateTime.utc_now(:second)
      },
      current_user
    )
  end

  def get_active_device_by_uid(uid) when is_binary(uid) do
    Repo.get_by(Device, device_uid: String.upcase(String.trim(uid)), status: "active")
  end

  def get_active_device_by_uid(_), do: nil

  def valid_device_token?(%Device{token_hash: stored_hash}, plain_token)
      when is_binary(stored_hash) and is_binary(plain_token) do
    candidate_hash = hash_token(plain_token)

    byte_size(stored_hash) == byte_size(candidate_hash) and
      Plug.Crypto.secure_compare(stored_hash, candidate_hash)
  end

  def valid_device_token?(_, _), do: false

  # Documents

  def list_documents(vehicle_id) do
    Document
    |> where([d], d.vehicle_id == ^vehicle_id)
    |> order_by([d], asc: d.expires_on, desc: d.id)
    |> Repo.all()
  end

  def create_document(%Vehicle{} = vehicle, attrs, current_user) do
    attrs =
      attrs
      |> stringify_keys()
      |> Map.put("vehicle_id", vehicle.id)
      |> actor_attrs(current_user, true)

    %Document{}
    |> Document.changeset(attrs)
    |> Repo.insert(prefix: Repo.current_tenant())
  end

  def update_document(%Vehicle{} = vehicle, id, attrs, current_user) do
    document =
      Document
      |> where([d], d.vehicle_id == ^vehicle.id)
      |> Repo.get!(id)

    document
    |> Document.changeset(actor_attrs(attrs, current_user, false))
    |> Repo.update(prefix: Repo.current_tenant())
  end

  def delete_document(%Vehicle{} = vehicle, id) do
    Document
    |> where([d], d.vehicle_id == ^vehicle.id)
    |> Repo.get!(id)
    |> Repo.delete(prefix: Repo.current_tenant())
  end

  # Shared helpers

  def validate_tenant_user(nil, _tenant_id), do: {:error, :user_id_required}

  def validate_tenant_user(user_id, tenant_id) do
    case Repo.get(User, user_id, prefix: "public") do
      %User{tenant_id: ^tenant_id, status: "active", deleted_at: nil} = user ->
        {:ok, user}

      nil ->
        {:error, :user_not_found}

      _ ->
        {:error, :invalid_tenant_user}
    end
  end

  def hash_token(token) when is_binary(token) do
    :crypto.hash(:sha256, token)
    |> Base.encode16(case: :lower)
  end

  def generate_token do
    32 |> :crypto.strong_rand_bytes() |> Base.url_encode64(padding: false)
  end

  def actor_attrs(attrs, current_user, creating?) do
    attrs = stringify_keys(attrs) |> Map.put("updated_by_id", current_user.id)
    if creating?, do: Map.put(attrs, "created_by_id", current_user.id), else: attrs
  end

  def stringify_keys(attrs) when is_map(attrs) do
    Map.new(attrs, fn {key, value} -> {to_string(key), value} end)
  end

  defp get_vehicle_device!(vehicle_id, id) do
    Device
    |> where([d], d.vehicle_id == ^vehicle_id)
    |> Repo.get!(id)
  end

  defp generate_device_uid do
    suffix = 8 |> :crypto.strong_rand_bytes() |> Base.encode16(case: :upper)
    "VT-#{suffix}"
  end

  defp filter_vehicle_status(query, nil), do: query
  defp filter_vehicle_status(query, ""), do: query
  defp filter_vehicle_status(query, status), do: where(query, [v], v.status == ^status)

  defp filter_vehicle_type(query, nil), do: query
  defp filter_vehicle_type(query, ""), do: query
  defp filter_vehicle_type(query, id), do: where(query, [v], v.vehicle_type_id == ^id)

  defp maybe_active(query, nil), do: query
  defp maybe_active(query, ""), do: query

  defp maybe_active(query, value) when value in [true, "true", "1", 1],
    do: where(query, [t], t.active)

  defp maybe_active(query, value) when value in [false, "false", "0", 0],
    do: where(query, [t], t.active == false)

  defp maybe_active(query, _), do: query

  defp truthy?(value), do: value in [true, "true", 1, "1"]

  defp normalize_code(value) when is_binary(value) do
    value
    |> String.trim()
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9_]+/, "_")
    |> String.trim("_")
  end

  defp normalize_code(value), do: value

  defp preload_ok({:ok, record}, associations), do: {:ok, Repo.preload(record, associations)}
  defp preload_ok(other, _associations), do: other

  defp unwrap_transaction({:ok, value}), do: {:ok, value}
  defp unwrap_transaction({:error, %Ecto.Changeset{} = changeset}), do: {:error, changeset}
  defp unwrap_transaction(other), do: other
end
