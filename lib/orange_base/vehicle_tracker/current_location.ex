defmodule OrangeBase.VehicleTracker.CurrentLocation do
  use Ecto.Schema
  import Ecto.Changeset

  alias OrangeBase.VehicleTracker.{Vehicle, Device, Trip}

  schema "vehicle_current_locations" do
    belongs_to :vehicle, Vehicle
    belongs_to :device, Device
    belongs_to :trip, Trip

    field :latitude, :float
    field :longitude, :float
    field :speed_kph, :float, default: 0.0
    field :heading, :float
    field :altitude, :float
    field :accuracy_metres, :float
    field :ignition_status, :boolean
    field :source, :string, default: "device"
    field :recorded_at, :utc_datetime
    field :received_at, :utc_datetime

    timestamps(type: :utc_datetime)
  end

  def changeset(location, attrs) do
    location
    |> cast(attrs, [
      :vehicle_id,
      :device_id,
      :trip_id,
      :latitude,
      :longitude,
      :speed_kph,
      :heading,
      :altitude,
      :accuracy_metres,
      :ignition_status,
      :source,
      :recorded_at,
      :received_at
    ])
    |> validate_required([
      :vehicle_id,
      :device_id,
      :latitude,
      :longitude,
      :speed_kph,
      :source,
      :recorded_at,
      :received_at
    ])
    |> validate_number(:latitude, greater_than_or_equal_to: -90, less_than_or_equal_to: 90)
    |> validate_number(:longitude, greater_than_or_equal_to: -180, less_than_or_equal_to: 180)
    |> validate_number(:speed_kph, greater_than_or_equal_to: 0, less_than_or_equal_to: 500)
    |> validate_number(:heading, greater_than_or_equal_to: 0, less_than: 360)
    |> validate_number(:accuracy_metres, greater_than_or_equal_to: 0)
    |> foreign_key_constraint(:vehicle_id)
    |> foreign_key_constraint(:device_id)
    |> foreign_key_constraint(:trip_id)
    |> unique_constraint(:vehicle_id)
  end
end
