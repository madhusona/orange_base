defmodule OrangeBaseWeb.API.VehicleTracker.DeviceLocationController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.VehicleTracker.Tracking
  alias OrangeBaseWeb.APIResponse
  alias OrangeBaseWeb.API.VehicleTracker.Serializer
  alias OrangeBaseWeb.OpenApi.Operations.VehicleTrackerOperation

  action_fallback OrangeBaseWeb.FallbackController

  def open_api_operation(action), do: VehicleTrackerOperation.operation(:device_location, action)

  def ingest(conn, %{"location" => location}) do
    case Tracking.ingest_location(conn.assigns.current_device, location) do
      {:ok, %{point: point, current_location: current}} ->
        APIResponse.success(
          conn,
          %{
            accepted: 1,
            point: Serializer.location_point(point),
            current_location: Serializer.location(current)
          },
          :created
        )

      {:error, %Ecto.Changeset{} = changeset} ->
        {:error, changeset}

      {:error, reason} ->
        tracking_error(conn, reason)
    end
  end

  def ingest(conn, %{"locations" => locations}) when is_list(locations) do
    case Tracking.ingest_batch(conn.assigns.current_device, locations) do
      {:ok, results} ->
        data =
          Enum.map(results, fn %{point: point, current_location: current} ->
            %{
              point: Serializer.location_point(point),
              current_location: Serializer.location(current)
            }
          end)

        APIResponse.success(conn, %{accepted: length(data), results: data}, :created)

      {:error, %Ecto.Changeset{} = changeset} ->
        {:error, changeset}

      {:error, reason} ->
        tracking_error(conn, reason)
    end
  end

  def ingest(conn, _params) do
    APIResponse.error(
      conn,
      "location_required",
      "Provide either location or locations",
      :unprocessable_entity
    )
  end

  defp tracking_error(conn, reason) do
    messages = %{
      device_not_active: "Tracking device is not active",
      vehicle_not_found: "Assigned vehicle was not found",
      vehicle_not_active: "Assigned vehicle is not active",
      trip_not_found: "Trip was not found",
      trip_not_running_for_vehicle: "Trip is not running for this vehicle",
      locations_required: "At least one location is required",
      too_many_locations: "A batch can contain at most 100 locations"
    }

    APIResponse.error(
      conn,
      to_string(reason),
      Map.get(messages, reason, "Location update failed"),
      :unprocessable_entity
    )
  end
end
