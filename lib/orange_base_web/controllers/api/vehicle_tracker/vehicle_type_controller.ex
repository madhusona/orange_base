defmodule OrangeBaseWeb.API.VehicleTracker.VehicleTypeController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.VehicleTracker.Registry
  alias OrangeBaseWeb.APIResponse
  alias OrangeBaseWeb.API.VehicleTracker.Serializer
  alias OrangeBaseWeb.OpenApi.Operations.VehicleTrackerOperation

  action_fallback OrangeBaseWeb.FallbackController

  def open_api_operation(action), do: VehicleTrackerOperation.operation(:vehicle_type, action)

  def index(conn, params) do
    %{data: types, meta: meta} = Registry.list_vehicle_types(params)
    APIResponse.success(conn, Enum.map(types, &Serializer.vehicle_type/1), :ok, meta)
  end

  def create(conn, %{"vehicle_type" => params}) do
    with {:ok, type} <- Registry.create_vehicle_type(params, conn.assigns.current_user) do
      APIResponse.success(conn, Serializer.vehicle_type(type), :created)
    end
  end

  def update(conn, %{"id" => id, "vehicle_type" => params}) do
    type = Registry.get_vehicle_type!(id)

    with {:ok, type} <- Registry.update_vehicle_type(type, params, conn.assigns.current_user) do
      APIResponse.success(conn, Serializer.vehicle_type(type))
    end
  end
end
