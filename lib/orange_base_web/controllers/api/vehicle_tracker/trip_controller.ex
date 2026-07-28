defmodule OrangeBaseWeb.API.VehicleTracker.TripController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.VehicleTracker.Trips
  alias OrangeBaseWeb.APIResponse
  alias OrangeBaseWeb.API.VehicleTracker.Serializer
  alias OrangeBaseWeb.OpenApi.Operations.VehicleTrackerOperation

  action_fallback OrangeBaseWeb.FallbackController

  def open_api_operation(action), do: VehicleTrackerOperation.operation(:trip, action)

  def index(conn, params) do
    %{data: trips, meta: meta} = Trips.list_trips(params)
    APIResponse.success(conn, Enum.map(trips, &Serializer.trip/1), :ok, meta)
  end

  def show(conn, %{"id" => id}) do
    APIResponse.success(conn, id |> Trips.get_trip!() |> Serializer.trip())
  end

  def create(conn, %{"trip" => params}) do
    case Trips.create_trip(params, conn.assigns.current_user) do
      {:ok, trip} -> APIResponse.success(conn, Serializer.trip(trip), :created)
      {:error, %Ecto.Changeset{} = changeset} -> {:error, changeset}
      {:error, reason} -> trip_error(conn, reason)
    end
  end

  def update(conn, %{"id" => id, "trip" => params}) do
    trip = Trips.get_trip!(id)

    case Trips.update_trip(trip, params, conn.assigns.current_user) do
      {:ok, trip} -> APIResponse.success(conn, Serializer.trip(trip))
      {:error, %Ecto.Changeset{} = changeset} -> {:error, changeset}
      {:error, reason} -> trip_error(conn, reason)
    end
  end

  def start(conn, %{"id" => id}) do
    transition(conn, Trips.start_trip(Trips.get_trip!(id), conn.assigns.current_user))
  end

  def pause(conn, %{"id" => id}) do
    transition(conn, Trips.pause_trip(Trips.get_trip!(id), conn.assigns.current_user))
  end

  def resume(conn, %{"id" => id}) do
    transition(conn, Trips.resume_trip(Trips.get_trip!(id), conn.assigns.current_user))
  end

  def complete(conn, %{"id" => id} = params) do
    attrs = Map.get(params, "trip", %{})
    transition(conn, Trips.complete_trip(Trips.get_trip!(id), attrs, conn.assigns.current_user))
  end

  def cancel(conn, %{"id" => id} = params) do
    attrs = Map.get(params, "trip", %{})
    transition(conn, Trips.cancel_trip(Trips.get_trip!(id), attrs, conn.assigns.current_user))
  end

  defp transition(conn, {:ok, trip}), do: APIResponse.success(conn, Serializer.trip(trip))
  defp transition(_conn, {:error, %Ecto.Changeset{} = changeset}), do: {:error, changeset}
  defp transition(conn, {:error, reason}), do: trip_error(conn, reason)

  defp trip_error(conn, reason) do
    messages = %{
      vehicle_id_required: "vehicle_id is required",
      vehicle_not_found: "Vehicle was not found",
      vehicle_not_active: "Vehicle must be active",
      user_not_found: "Operator user was not found",
      invalid_tenant_user: "Operator must be active and belong to the tenant",
      trip_cannot_start: "Trip cannot be started from its current status",
      trip_cannot_complete: "Trip cannot be completed from its current status",
      trip_cannot_cancel: "Trip cannot be cancelled from its current status",
      invalid_trip_transition: "Invalid trip status transition"
    }

    APIResponse.error(
      conn,
      to_string(reason),
      Map.get(messages, reason, "Trip operation failed"),
      :unprocessable_entity
    )
  end
end
