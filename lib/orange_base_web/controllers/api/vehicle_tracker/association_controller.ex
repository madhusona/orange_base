defmodule OrangeBaseWeb.API.VehicleTracker.AssociationController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.VehicleTracker.Registry
  alias OrangeBaseWeb.APIResponse
  alias OrangeBaseWeb.API.VehicleTracker.Serializer
  alias OrangeBaseWeb.OpenApi.Operations.VehicleTrackerOperation

  action_fallback OrangeBaseWeb.FallbackController

  def open_api_operation(action), do: VehicleTrackerOperation.operation(:association, action)

  # People

  def person_index(conn, %{"vehicle_id" => vehicle_id}) do
    vehicle = Registry.get_vehicle!(vehicle_id)
    data = Registry.list_person_assignments(vehicle.id) |> Enum.map(&Serializer.assignment/1)
    APIResponse.success(conn, data)
  end

  def person_create(conn, %{"vehicle_id" => vehicle_id, "assignment" => params}) do
    vehicle = Registry.get_vehicle!(vehicle_id)

    case Registry.create_person_assignment(vehicle, params, conn.assigns.current_user) do
      {:ok, assignment} ->
        APIResponse.success(conn, Serializer.assignment(assignment), :created)

      {:error, %Ecto.Changeset{} = changeset} ->
        {:error, changeset}

      {:error, reason} ->
        business_error(conn, reason)
    end
  end

  def person_end(conn, %{"vehicle_id" => vehicle_id, "id" => id}) do
    vehicle = Registry.get_vehicle!(vehicle_id)

    with {:ok, assignment} <-
           Registry.end_person_assignment(vehicle, id, conn.assigns.current_user) do
      APIResponse.success(conn, Serializer.assignment(assignment))
    end
  end

  # Devices

  def device_index(conn, %{"vehicle_id" => vehicle_id}) do
    vehicle = Registry.get_vehicle!(vehicle_id)
    data = Registry.list_devices(vehicle.id) |> Enum.map(&Serializer.device/1)
    APIResponse.success(conn, data)
  end

  def device_create(conn, %{"vehicle_id" => vehicle_id, "device" => params}) do
    vehicle = Registry.get_vehicle!(vehicle_id)

    case Registry.create_device(vehicle, params, conn.assigns.current_user) do
      {:ok, device, plain_token} ->
        APIResponse.success(
          conn,
          %{device: Serializer.device(device), api_token: plain_token},
          :created
        )

      {:error, changeset} ->
        {:error, changeset}
    end
  end

  def device_update(conn, %{"vehicle_id" => vehicle_id, "id" => id, "device" => params}) do
    vehicle = Registry.get_vehicle!(vehicle_id)

    with {:ok, device} <- Registry.update_device(vehicle, id, params, conn.assigns.current_user) do
      APIResponse.success(conn, Serializer.device(device))
    end
  end

  def device_rotate_token(conn, %{"vehicle_id" => vehicle_id, "id" => id}) do
    vehicle = Registry.get_vehicle!(vehicle_id)

    case Registry.rotate_device_token(vehicle, id, conn.assigns.current_user) do
      {:ok, device, plain_token} ->
        APIResponse.success(conn, %{device: Serializer.device(device), api_token: plain_token})

      {:error, changeset} ->
        {:error, changeset}
    end
  end

  def device_remove(conn, %{"vehicle_id" => vehicle_id, "id" => id}) do
    vehicle = Registry.get_vehicle!(vehicle_id)

    with {:ok, device} <- Registry.remove_device(vehicle, id, conn.assigns.current_user) do
      APIResponse.success(conn, Serializer.device(device))
    end
  end

  # Documents

  def document_index(conn, %{"vehicle_id" => vehicle_id}) do
    vehicle = Registry.get_vehicle!(vehicle_id)
    data = Registry.list_documents(vehicle.id) |> Enum.map(&Serializer.document/1)
    APIResponse.success(conn, data)
  end

  def document_create(conn, %{"vehicle_id" => vehicle_id, "document" => params}) do
    vehicle = Registry.get_vehicle!(vehicle_id)

    with {:ok, document} <- Registry.create_document(vehicle, params, conn.assigns.current_user) do
      APIResponse.success(conn, Serializer.document(document), :created)
    end
  end

  def document_update(conn, %{
        "vehicle_id" => vehicle_id,
        "id" => id,
        "document" => params
      }) do
    vehicle = Registry.get_vehicle!(vehicle_id)

    with {:ok, document} <-
           Registry.update_document(vehicle, id, params, conn.assigns.current_user) do
      APIResponse.success(conn, Serializer.document(document))
    end
  end

  def document_delete(conn, %{"vehicle_id" => vehicle_id, "id" => id}) do
    vehicle = Registry.get_vehicle!(vehicle_id)

    with {:ok, _document} <- Registry.delete_document(vehicle, id) do
      send_resp(conn, :no_content, "")
    end
  end

  defp business_error(conn, :user_id_required),
    do: APIResponse.error(conn, "user_id_required", "user_id is required", :unprocessable_entity)

  defp business_error(conn, :user_not_found),
    do: APIResponse.error(conn, "user_not_found", "User was not found", :unprocessable_entity)

  defp business_error(conn, :invalid_tenant_user),
    do:
      APIResponse.error(
        conn,
        "invalid_tenant_user",
        "User must be active and belong to the current tenant",
        :unprocessable_entity
      )

  defp business_error(conn, reason),
    do: APIResponse.error(conn, to_string(reason), "Assignment failed", :unprocessable_entity)
end
