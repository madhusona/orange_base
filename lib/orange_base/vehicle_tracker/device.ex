defmodule OrangeBase.VehicleTracker.Device do
  use Ecto.Schema
  import Ecto.Changeset

  alias OrangeBase.VehicleTracker.Vehicle

  @device_types ~w(gps_hardware android_phone ios_phone obd_device iot_tracker external_provider)
  @statuses ~w(active inactive removed faulty blocked)

  schema "vehicle_devices" do
    belongs_to :vehicle, Vehicle

    field :device_type, :string, default: "gps_hardware"
    field :device_uid, :string
    field :imei, :string
    field :sim_number, :string
    field :mobile_number, :string
    field :provider, :string
    field :token_hash, :string, redact: true
    field :status, :string, default: "active"
    field :installed_at, :utc_datetime
    field :removed_at, :utc_datetime
    field :last_seen_at, :utc_datetime
    field :firmware_version, :string
    field :metadata, :map, default: %{}
    field :created_by_id, :id
    field :updated_by_id, :id

    timestamps(type: :utc_datetime)
  end

  def changeset(device, attrs) do
    device
    |> cast(attrs, [
      :vehicle_id,
      :device_type,
      :device_uid,
      :imei,
      :sim_number,
      :mobile_number,
      :provider,
      :token_hash,
      :status,
      :installed_at,
      :removed_at,
      :last_seen_at,
      :firmware_version,
      :metadata,
      :created_by_id,
      :updated_by_id
    ])
    |> update_change(:device_uid, &normalize_uid/1)
    |> validate_required([:vehicle_id, :device_type, :device_uid, :token_hash, :status])
    |> validate_length(:device_uid, min: 4, max: 100)
    |> validate_length(:token_hash, is: 64)
    |> validate_inclusion(:device_type, @device_types)
    |> validate_inclusion(:status, @statuses)
    |> foreign_key_constraint(:vehicle_id)
    |> unique_constraint(:device_uid)
    |> unique_constraint(:imei, name: :vehicle_devices_imei_index)
  end

  defp normalize_uid(value) when is_binary(value) do
    value |> String.trim() |> String.upcase()
  end

  defp normalize_uid(value), do: value
end
