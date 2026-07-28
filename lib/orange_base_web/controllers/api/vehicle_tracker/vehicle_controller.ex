defmodule OrangeBaseWeb.API.VehicleTracker.VehicleController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.VehicleTracker.Registry
  alias OrangeBaseWeb.APIResponse
  alias OrangeBaseWeb.API.VehicleTracker.Serializer
  alias OrangeBaseWeb.OpenApi.Operations.VehicleTrackerOperation

  action_fallback OrangeBaseWeb.FallbackController

  def open_api_operation(action), do: VehicleTrackerOperation.operation(:vehicle, action)

  def index(conn, params) do
    %{data: vehicles, meta: meta} = Registry.list_vehicles(params)
    APIResponse.success(conn, Enum.map(vehicles, &Serializer.vehicle/1), :ok, meta)
  end

  def deleted(conn, params) do
    %{data: vehicles, meta: meta} = Registry.list_deleted_vehicles(params)
    APIResponse.success(conn, Enum.map(vehicles, &Serializer.vehicle/1), :ok, meta)
  end

  def show(conn, %{"id" => id}) do
    APIResponse.success(conn, id |> Registry.get_vehicle!() |> Serializer.vehicle())
  end

  def create(conn, %{"vehicle" => params}) do
    with {:ok, vehicle} <- Registry.create_vehicle(params, conn.assigns.current_user) do
      APIResponse.success(conn, Serializer.vehicle(vehicle), :created)
    end
  end

  def update(conn, %{"id" => id, "vehicle" => params}) do
    vehicle = Registry.get_vehicle!(id)

    with {:ok, vehicle} <- Registry.update_vehicle(vehicle, params, conn.assigns.current_user) do
      APIResponse.success(conn, Serializer.vehicle(vehicle))
    end
  end

  def delete(conn, %{"id" => id}) do
    vehicle = Registry.get_vehicle!(id)

    with {:ok, _vehicle} <- Registry.delete_vehicle(vehicle, conn.assigns.current_user) do
      send_resp(conn, :no_content, "")
    end
  end

  def restore(conn, %{"id" => id}) do
    vehicle = Registry.get_deleted_vehicle!(id)

    with {:ok, vehicle} <- Registry.restore_vehicle(vehicle, conn.assigns.current_user) do
      APIResponse.success(conn, Serializer.vehicle(vehicle))
    end
  end
end
