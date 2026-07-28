defmodule OrangeBase.VehicleTracker.TrackingToken do
  use Ecto.Schema
  import Ecto.Changeset

  alias OrangeBase.VehicleTracker.{Vehicle, Trip}

  schema "vehicle_tracking_tokens" do
    belongs_to :vehicle, Vehicle
    belongs_to :trip, Trip

    field :token_hash, :string, redact: true
    field :purpose, :string, default: "live_tracking"
    field :valid_from, :utc_datetime
    field :expires_at, :utc_datetime
    field :revoked_at, :utc_datetime
    field :maximum_uses, :integer
    field :access_count, :integer, default: 0
    field :last_accessed_at, :utc_datetime
    field :created_by_id, :id
    field :updated_by_id, :id

    timestamps(type: :utc_datetime)
  end

  def changeset(token, attrs) do
    token
    |> cast(attrs, [
      :vehicle_id,
      :trip_id,
      :token_hash,
      :purpose,
      :valid_from,
      :expires_at,
      :revoked_at,
      :maximum_uses,
      :access_count,
      :last_accessed_at,
      :created_by_id,
      :updated_by_id
    ])
    |> update_change(:purpose, &normalize_code/1)
    |> validate_required([:vehicle_id, :token_hash, :purpose, :expires_at])
    |> validate_length(:token_hash, is: 64)
    |> validate_format(:purpose, ~r/^[a-z][a-z0-9_]{1,48}$/)
    |> validate_number(:maximum_uses, greater_than: 0)
    |> validate_number(:access_count, greater_than_or_equal_to: 0)
    |> validate_expiry()
    |> foreign_key_constraint(:vehicle_id)
    |> foreign_key_constraint(:trip_id)
    |> unique_constraint(:token_hash)
  end

  defp validate_expiry(changeset) do
    valid_from = get_field(changeset, :valid_from)
    expires_at = get_field(changeset, :expires_at)

    if valid_from && expires_at && DateTime.compare(expires_at, valid_from) != :gt do
      add_error(changeset, :expires_at, "must be after valid_from")
    else
      changeset
    end
  end

  defp normalize_code(value) when is_binary(value) do
    value
    |> String.trim()
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9_]+/, "_")
    |> String.trim("_")
  end

  defp normalize_code(value), do: value
end
