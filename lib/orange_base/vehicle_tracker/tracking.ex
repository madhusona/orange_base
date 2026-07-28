defmodule OrangeBase.VehicleTracker.Tracking do
  @moduledoc "High-frequency GPS ingestion and latest/history read models."

  import Ecto.Query, warn: false

  alias OrangeBase.Repo

  alias OrangeBase.VehicleTracker.{
    Device,
    Vehicle,
    Trip,
    CurrentLocation,
    LocationPoint
  }

  alias OrangeBase.VehicleTracker.{Registry, Trips}

  @max_history_limit 1_000

  def ingest_location(%Device{status: "active"} = device, attrs) do
    attrs = Registry.stringify_keys(attrs)

    with %Vehicle{status: "active", deleted_at: nil} <- Repo.get(Vehicle, device.vehicle_id),
         {:ok, trip_id} <- resolve_trip_id(device.vehicle_id, attrs["trip_id"]) do
      received_at = DateTime.utc_now(:second)

      point_attrs =
        attrs
        |> Map.put("vehicle_id", device.vehicle_id)
        |> Map.put("device_id", device.id)
        |> Map.put("trip_id", trip_id)
        |> Map.put_new("speed_kph", 0.0)
        |> Map.put_new("source", "device")
        |> Map.put_new("recorded_at", received_at)
        |> Map.put("received_at", received_at)

      Repo.transaction(fn ->
        point =
          case %LocationPoint{}
               |> LocationPoint.changeset(point_attrs)
               |> Repo.insert(prefix: Repo.current_tenant()) do
            {:ok, point} -> point
            {:error, changeset} -> Repo.rollback(changeset)
          end

        current = upsert_current_location(point_attrs)

        device
        |> Ecto.Changeset.change(last_seen_at: received_at)
        |> Repo.update!(prefix: Repo.current_tenant())

        broadcast_location(current)
        %{point: point, current_location: current}
      end)
      |> unwrap_transaction()
    else
      nil -> {:error, :vehicle_not_found}
      %Vehicle{} -> {:error, :vehicle_not_active}
      {:error, reason} -> {:error, reason}
    end
  end

  def ingest_location(%Device{}, _attrs), do: {:error, :device_not_active}

  def ingest_batch(%Device{} = device, locations) when is_list(locations) do
    cond do
      locations == [] ->
        {:error, :locations_required}

      length(locations) > 100 ->
        {:error, :too_many_locations}

      true ->
        Enum.reduce_while(locations, {:ok, []}, fn attrs, {:ok, acc} ->
          case ingest_location(device, attrs) do
            {:ok, result} -> {:cont, {:ok, [result | acc]}}
            {:error, reason} -> {:halt, {:error, reason}}
          end
        end)
        |> case do
          {:ok, results} -> {:ok, Enum.reverse(results)}
          other -> other
        end
    end
  end

  def get_latest(vehicle_id) do
    CurrentLocation
    |> where([c], c.vehicle_id == ^vehicle_id)
    |> Repo.one()
  end

  def list_fleet_latest do
    from(c in CurrentLocation,
      join: v in Vehicle,
      on: v.id == c.vehicle_id,
      where: is_nil(v.deleted_at),
      order_by: [desc: c.recorded_at],
      select: %{location: c, vehicle: v}
    )
    |> Repo.all()
  end

  def list_history(vehicle_id, params \\ %{}) do
    limit = parse_limit(params["limit"])

    LocationPoint
    |> where([p], p.vehicle_id == ^vehicle_id)
    |> maybe_trip(params["trip_id"])
    |> maybe_from(params["from"])
    |> maybe_to(params["to"])
    |> order_by([p], desc: p.recorded_at)
    |> limit(^limit)
    |> Repo.all()
  end

  def subscribe(vehicle_id) do
    Phoenix.PubSub.subscribe(OrangeBase.PubSub, topic(vehicle_id))
  end

  defp upsert_current_location(attrs) do
    vehicle_id = attrs["vehicle_id"]
    recorded_at = normalize_datetime(attrs["recorded_at"])

    case Repo.get_by(CurrentLocation, vehicle_id: vehicle_id) do
      nil ->
        case %CurrentLocation{}
             |> CurrentLocation.changeset(attrs)
             |> Repo.insert(
               prefix: Repo.current_tenant(),
               on_conflict: :nothing,
               conflict_target: [:vehicle_id]
             ) do
          {:ok, _current} ->
            update_existing_current(vehicle_id, attrs, recorded_at)

          {:error, changeset} ->
            Repo.rollback(changeset)
        end

      %CurrentLocation{} = current ->
        if newer_or_equal?(recorded_at, current.recorded_at) do
          case current
               |> CurrentLocation.changeset(attrs)
               |> Repo.update(prefix: Repo.current_tenant()) do
            {:ok, updated} -> updated
            {:error, changeset} -> Repo.rollback(changeset)
          end
        else
          current
        end
    end
  end

  defp update_existing_current(vehicle_id, attrs, recorded_at) do
    current = Repo.get_by!(CurrentLocation, vehicle_id: vehicle_id)

    if newer_or_equal?(recorded_at, current.recorded_at) do
      case current
           |> CurrentLocation.changeset(attrs)
           |> Repo.update(prefix: Repo.current_tenant()) do
        {:ok, updated} -> updated
        {:error, changeset} -> Repo.rollback(changeset)
      end
    else
      current
    end
  end

  defp resolve_trip_id(vehicle_id, nil) do
    trip_id =
      case Trips.get_running_trip_for_vehicle(vehicle_id) do
        nil -> nil
        trip -> trip.id
      end

    {:ok, trip_id}
  end

  defp resolve_trip_id(vehicle_id, ""), do: resolve_trip_id(vehicle_id, nil)

  defp resolve_trip_id(vehicle_id, trip_id) do
    case Repo.get(Trip, trip_id) do
      %Trip{vehicle_id: ^vehicle_id, status: status} when status in ["started", "paused"] ->
        {:ok, trip_id}

      nil ->
        {:error, :trip_not_found}

      _ ->
        {:error, :trip_not_running_for_vehicle}
    end
  end

  defp broadcast_location(%CurrentLocation{} = current) do
    Phoenix.PubSub.broadcast(
      OrangeBase.PubSub,
      topic(current.vehicle_id),
      {:vehicle_location_updated, current}
    )
  end

  defp topic(vehicle_id) do
    "vehicle_tracker:#{Repo.current_tenant()}:vehicle:#{vehicle_id}"
  end

  defp newer_or_equal?(nil, _existing), do: false
  defp newer_or_equal?(_incoming, nil), do: true

  defp newer_or_equal?(incoming, existing) do
    DateTime.compare(incoming, existing) in [:gt, :eq]
  end

  defp normalize_datetime(%DateTime{} = dt), do: DateTime.truncate(dt, :second)

  defp normalize_datetime(value) when is_binary(value) do
    case DateTime.from_iso8601(value) do
      {:ok, dt, _offset} -> DateTime.truncate(dt, :second)
      _ -> nil
    end
  end

  defp normalize_datetime(_), do: nil

  defp maybe_trip(query, nil), do: query
  defp maybe_trip(query, ""), do: query
  defp maybe_trip(query, trip_id), do: where(query, [p], p.trip_id == ^trip_id)

  defp maybe_from(query, nil), do: query
  defp maybe_from(query, ""), do: query

  defp maybe_from(query, value) do
    case normalize_datetime(value) do
      nil -> query
      dt -> where(query, [p], p.recorded_at >= ^dt)
    end
  end

  defp maybe_to(query, nil), do: query
  defp maybe_to(query, ""), do: query

  defp maybe_to(query, value) do
    case normalize_datetime(value) do
      nil -> query
      dt -> where(query, [p], p.recorded_at <= ^dt)
    end
  end

  defp parse_limit(value) when is_integer(value), do: value |> max(1) |> min(@max_history_limit)

  defp parse_limit(value) when is_binary(value) do
    case Integer.parse(value) do
      {number, _} -> parse_limit(number)
      _ -> 500
    end
  end

  defp parse_limit(_), do: 500

  defp unwrap_transaction({:ok, value}), do: {:ok, value}
  defp unwrap_transaction({:error, %Ecto.Changeset{} = changeset}), do: {:error, changeset}
  defp unwrap_transaction(other), do: other
end
