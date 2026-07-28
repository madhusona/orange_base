defmodule OrangeBase.VehicleTracker.PublicTracking do
  @moduledoc "Time-limited public tracking links for parents, passengers and customers."

  import Ecto.Query, warn: false

  alias OrangeBase.Repo
  alias OrangeBase.VehicleTracker.{TrackingToken, Vehicle, Trip}
  alias OrangeBase.VehicleTracker.{Registry, Tracking}

  @default_expiry_minutes 120
  @max_expiry_minutes 43_200

  @doc "Creates a public token and returns the plain token only once."
  def create_token(%Vehicle{} = vehicle, attrs, current_user) do
    attrs = Registry.stringify_keys(attrs)
    token = Registry.generate_token()
    now = DateTime.utc_now(:second)

    with :ok <- validate_optional_trip(vehicle.id, attrs["trip_id"]),
         {:ok, expires_at} <- resolve_expiry(attrs, now) do
      token_attrs =
        attrs
        |> Map.drop(["expires_in_minutes"])
        |> Map.put("vehicle_id", vehicle.id)
        |> Map.put("token_hash", Registry.hash_token(token))
        |> Map.put_new("purpose", "live_tracking")
        |> Map.put_new("valid_from", now)
        |> Map.put("expires_at", expires_at)
        |> Map.put("created_by_id", current_user.id)
        |> Map.put("updated_by_id", current_user.id)

      case %TrackingToken{}
           |> TrackingToken.changeset(token_attrs)
           |> Repo.insert(prefix: Repo.current_tenant()) do
        {:ok, tracking_token} -> {:ok, tracking_token, token}
        {:error, changeset} -> {:error, changeset}
      end
    end
  end

  def list_tokens(vehicle_id) do
    TrackingToken
    |> where([t], t.vehicle_id == ^vehicle_id)
    |> order_by([t], desc: t.inserted_at)
    |> Repo.all()
  end

  def revoke_token(%Vehicle{} = vehicle, id, current_user) do
    token =
      TrackingToken
      |> where([t], t.vehicle_id == ^vehicle.id)
      |> Repo.get!(id)

    token
    |> TrackingToken.changeset(%{
      "revoked_at" => DateTime.utc_now(:second),
      "updated_by_id" => current_user.id
    })
    |> Repo.update(prefix: Repo.current_tenant())
  end

  def resolve_token(plain_token) when is_binary(plain_token) do
    now = DateTime.utc_now(:second)
    hash = Registry.hash_token(plain_token)

    token =
      Repo.one(
        from t in TrackingToken,
          where:
            t.token_hash == ^hash and
              is_nil(t.revoked_at) and
              t.expires_at > ^now and
              (is_nil(t.valid_from) or t.valid_from <= ^now) and
              (is_nil(t.maximum_uses) or t.access_count < t.maximum_uses),
          limit: 1
      )

    case token do
      nil ->
        {:error, :tracking_token_invalid}

      %TrackingToken{} = token ->
        {1, _} =
          from(t in TrackingToken, where: t.id == ^token.id)
          |> Repo.update_all(
            inc: [access_count: 1],
            set: [last_accessed_at: now, updated_at: now]
          )

        {:ok, token, Tracking.get_latest(token.vehicle_id)}
    end
  end

  defp validate_optional_trip(_vehicle_id, nil), do: :ok
  defp validate_optional_trip(_vehicle_id, ""), do: :ok

  defp validate_optional_trip(vehicle_id, trip_id) do
    case Repo.get(Trip, trip_id) do
      %Trip{vehicle_id: ^vehicle_id} -> :ok
      nil -> {:error, :trip_not_found}
      _ -> {:error, :trip_vehicle_mismatch}
    end
  end

  defp resolve_expiry(%{"expires_at" => %DateTime{} = expires_at}, now) do
    validate_future_expiry(expires_at, now)
  end

  defp resolve_expiry(%{"expires_at" => value}, now) when is_binary(value) do
    case DateTime.from_iso8601(value) do
      {:ok, expires_at, _offset} ->
        validate_future_expiry(DateTime.truncate(expires_at, :second), now)

      _ ->
        {:error, :invalid_expires_at}
    end
  end

  defp resolve_expiry(attrs, now) do
    minutes = parse_minutes(attrs["expires_in_minutes"])
    {:ok, DateTime.add(now, minutes * 60, :second)}
  end

  defp validate_future_expiry(expires_at, now) do
    if DateTime.compare(expires_at, now) == :gt do
      {:ok, expires_at}
    else
      {:error, :expiry_must_be_future}
    end
  end

  defp parse_minutes(nil), do: @default_expiry_minutes

  defp parse_minutes(value) when is_integer(value),
    do: value |> max(1) |> min(@max_expiry_minutes)

  defp parse_minutes(value) when is_binary(value) do
    case Integer.parse(value) do
      {number, _} -> parse_minutes(number)
      _ -> @default_expiry_minutes
    end
  end

  defp parse_minutes(_), do: @default_expiry_minutes
end
