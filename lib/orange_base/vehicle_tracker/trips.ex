defmodule OrangeBase.VehicleTracker.Trips do
  @moduledoc "Generic trips shared by school transport, ride-hailing and other fleet workflows."

  import Ecto.Query, warn: false

  alias OrangeBase.Repo
  alias OrangeBase.Core.Pagination
  alias OrangeBase.VehicleTracker.{Trip, Vehicle}
  alias OrangeBase.VehicleTracker.Registry

  def list_trips(params \\ %{}) do
    Trip
    |> filter(:vehicle_id, params["vehicle_id"])
    |> filter(:status, params["status"])
    |> filter(:service_type, params["service_type"])
    |> order_by([t], desc: t.inserted_at)
    |> Pagination.paginate(params)
  end

  def get_trip!(id), do: Repo.get!(Trip, id)

  def get_running_trip_for_vehicle(vehicle_id) do
    Repo.one(
      from t in Trip,
        where: t.vehicle_id == ^vehicle_id and t.status in ["started", "paused"],
        order_by: [desc: t.actual_start_at, desc: t.id],
        limit: 1
    )
  end

  def create_trip(attrs, current_user) do
    attrs = Registry.actor_attrs(attrs, current_user, true)
    operator_user_id = attrs["primary_operator_user_id"]

    with {:ok, _vehicle} <- validate_active_vehicle(attrs["vehicle_id"]),
         :ok <- validate_optional_operator(operator_user_id, current_user.tenant_id) do
      %Trip{}
      |> Trip.changeset(attrs)
      |> Repo.insert(prefix: Repo.current_tenant())
    end
  end

  def update_trip(%Trip{} = trip, attrs, current_user) do
    attrs =
      attrs
      |> Registry.stringify_keys()
      |> Map.drop(["status", "actual_start_at", "actual_end_at", "vehicle_id"])
      |> Registry.actor_attrs(current_user, false)

    operator_user_id = attrs["primary_operator_user_id"]

    with :ok <- validate_optional_operator(operator_user_id, current_user.tenant_id) do
      trip
      |> Trip.changeset(attrs)
      |> Repo.update(prefix: Repo.current_tenant())
    end
  end

  def start_trip(%Trip{} = trip, current_user) do
    if trip.status in ["planned", "assigned", "accepted", "driver_arriving", "ready", "paused"] do
      now = DateTime.utc_now(:second)

      trip
      |> Trip.changeset(%{
        "status" => "started",
        "actual_start_at" => trip.actual_start_at || now,
        "updated_by_id" => current_user.id
      })
      |> Repo.update(prefix: Repo.current_tenant())
    else
      {:error, :trip_cannot_start}
    end
  end

  def pause_trip(%Trip{} = trip, current_user) do
    transition(trip, ["started"], "paused", current_user)
  end

  def resume_trip(%Trip{} = trip, current_user) do
    transition(trip, ["paused"], "started", current_user)
  end

  def complete_trip(%Trip{} = trip, attrs, current_user) do
    if trip.status in ["started", "paused", "ready"] do
      attrs =
        attrs
        |> Registry.stringify_keys()
        |> Map.put("status", "completed")
        |> Map.put_new("actual_end_at", DateTime.utc_now(:second))
        |> Map.put("updated_by_id", current_user.id)

      trip
      |> Trip.changeset(attrs)
      |> Repo.update(prefix: Repo.current_tenant())
    else
      {:error, :trip_cannot_complete}
    end
  end

  def cancel_trip(%Trip{} = trip, attrs, current_user) do
    if trip.status in ["completed", "cancelled"] do
      {:error, :trip_cannot_cancel}
    else
      attrs =
        attrs
        |> Registry.stringify_keys()
        |> Map.put("status", "cancelled")
        |> Map.put_new("actual_end_at", DateTime.utc_now(:second))
        |> Map.put("updated_by_id", current_user.id)

      trip
      |> Trip.changeset(attrs)
      |> Repo.update(prefix: Repo.current_tenant())
    end
  end

  defp transition(%Trip{} = trip, allowed, target, current_user) do
    if trip.status in allowed do
      trip
      |> Trip.changeset(%{"status" => target, "updated_by_id" => current_user.id})
      |> Repo.update(prefix: Repo.current_tenant())
    else
      {:error, :invalid_trip_transition}
    end
  end

  defp validate_active_vehicle(nil), do: {:error, :vehicle_id_required}

  defp validate_active_vehicle(vehicle_id) do
    case Repo.get(Vehicle, vehicle_id) do
      %Vehicle{status: "active", deleted_at: nil} = vehicle -> {:ok, vehicle}
      nil -> {:error, :vehicle_not_found}
      _ -> {:error, :vehicle_not_active}
    end
  end

  defp validate_optional_operator(nil, _tenant_id), do: :ok
  defp validate_optional_operator("", _tenant_id), do: :ok

  defp validate_optional_operator(user_id, tenant_id) do
    case Registry.validate_tenant_user(user_id, tenant_id) do
      {:ok, _user} -> :ok
      {:error, reason} -> {:error, reason}
    end
  end

  defp filter(query, _field, nil), do: query
  defp filter(query, _field, ""), do: query
  defp filter(query, field, value), do: where(query, [t], field(t, ^field) == ^value)
end
