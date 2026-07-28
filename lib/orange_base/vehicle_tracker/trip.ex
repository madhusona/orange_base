defmodule OrangeBase.VehicleTracker.Trip do
  use Ecto.Schema
  import Ecto.Changeset

  alias OrangeBase.VehicleTracker.Vehicle

  @statuses ~w(planned assigned accepted driver_arriving ready started paused completed cancelled failed)

  schema "vehicle_trips" do
    belongs_to :vehicle, Vehicle

    # Public-schema OrangeBase user ID.
    field :primary_operator_user_id, :id
    field :service_type, :string, default: "other"
    field :reference_type, :string
    field :reference_id, :string
    field :status, :string, default: "planned"
    field :scheduled_start_at, :utc_datetime
    field :actual_start_at, :utc_datetime
    field :scheduled_end_at, :utc_datetime
    field :actual_end_at, :utc_datetime
    field :origin_name, :string
    field :origin_latitude, :float
    field :origin_longitude, :float
    field :destination_name, :string
    field :destination_latitude, :float
    field :destination_longitude, :float
    field :passenger_count, :integer
    field :distance_metres, :integer
    field :duration_seconds, :integer
    field :notes, :string
    field :metadata, :map, default: %{}
    field :created_by_id, :id
    field :updated_by_id, :id

    timestamps(type: :utc_datetime)
  end

  def changeset(trip, attrs) do
    trip
    |> cast(attrs, [
      :vehicle_id,
      :primary_operator_user_id,
      :service_type,
      :reference_type,
      :reference_id,
      :status,
      :scheduled_start_at,
      :actual_start_at,
      :scheduled_end_at,
      :actual_end_at,
      :origin_name,
      :origin_latitude,
      :origin_longitude,
      :destination_name,
      :destination_latitude,
      :destination_longitude,
      :passenger_count,
      :distance_metres,
      :duration_seconds,
      :notes,
      :metadata,
      :created_by_id,
      :updated_by_id
    ])
    |> update_change(:service_type, &normalize_code/1)
    |> update_change(:reference_type, &normalize_optional_code/1)
    |> validate_required([:vehicle_id, :service_type, :status])
    |> validate_format(:service_type, ~r/^[a-z][a-z0-9_]{1,48}$/)
    |> validate_format(:reference_type, ~r/^[a-z][a-z0-9_]{1,48}$/)
    |> validate_inclusion(:status, @statuses)
    |> validate_number(:passenger_count, greater_than_or_equal_to: 0)
    |> validate_number(:distance_metres, greater_than_or_equal_to: 0)
    |> validate_number(:duration_seconds, greater_than_or_equal_to: 0)
    |> validate_coordinate_pair(:origin_latitude, :origin_longitude)
    |> validate_coordinate_pair(:destination_latitude, :destination_longitude)
    |> validate_time_order(:scheduled_start_at, :scheduled_end_at)
    |> validate_time_order(:actual_start_at, :actual_end_at)
    |> foreign_key_constraint(:vehicle_id)
    |> unique_constraint(:vehicle_id, name: :vehicle_one_running_trip_index)
  end

  defp validate_coordinate_pair(changeset, lat_field, lon_field) do
    lat = get_field(changeset, lat_field)
    lon = get_field(changeset, lon_field)

    cond do
      is_nil(lat) and is_nil(lon) ->
        changeset

      is_nil(lat) or is_nil(lon) ->
        changeset
        |> add_error(lat_field, "must be provided together with longitude")
        |> add_error(lon_field, "must be provided together with latitude")

      lat < -90 or lat > 90 ->
        add_error(changeset, lat_field, "must be between -90 and 90")

      lon < -180 or lon > 180 ->
        add_error(changeset, lon_field, "must be between -180 and 180")

      true ->
        changeset
    end
  end

  defp validate_time_order(changeset, start_field, end_field) do
    start_at = get_field(changeset, start_field)
    end_at = get_field(changeset, end_field)

    if start_at && end_at && DateTime.compare(end_at, start_at) == :lt do
      add_error(changeset, end_field, "must be on or after #{start_field}")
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

  defp normalize_optional_code(value) when is_binary(value) do
    case normalize_code(value) do
      "" -> nil
      normalized -> normalized
    end
  end

  defp normalize_optional_code(value), do: value
end
