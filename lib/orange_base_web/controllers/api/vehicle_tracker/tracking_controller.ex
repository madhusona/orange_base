defmodule OrangeBaseWeb.API.VehicleTracker.TrackingController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.VehicleTracker.{Registry, Tracking}
  alias OrangeBaseWeb.APIResponse
  alias OrangeBaseWeb.API.VehicleTracker.Serializer
  alias OrangeBaseWeb.OpenApi.Operations.VehicleTrackerOperation

  def open_api_operation(action), do: VehicleTrackerOperation.operation(:tracking, action)

  def latest(conn, %{"vehicle_id" => vehicle_id}) do
    vehicle = Registry.get_vehicle!(vehicle_id)
    APIResponse.success(conn, Serializer.location(Tracking.get_latest(vehicle.id)))
  end

  def fleet_latest(conn, _params) do
    data =
      Tracking.list_fleet_latest()
      |> Enum.map(fn %{vehicle: vehicle, location: location} ->
        %{
          vehicle: Serializer.vehicle(vehicle),
          location: Serializer.location(location)
        }
      end)

    APIResponse.success(conn, data)
  end

  def history(conn, %{"vehicle_id" => vehicle_id} = params) do
    vehicle = Registry.get_vehicle!(vehicle_id)

    data =
      Tracking.list_history(vehicle.id, params)
      |> Enum.map(&Serializer.location_point/1)

    APIResponse.success(conn, data)
  end
end
