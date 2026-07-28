defmodule OrangeBase.VehicleTracker.Vehicle do
  use Ecto.Schema
  import Ecto.Changeset

  alias OrangeBase.VehicleTracker.{
    VehicleType,
    PersonAssignment,
    Device,
    Document,
    Trip,
    CurrentLocation
  }

  @fuel_types ~w(petrol diesel cng lpg electric hybrid hydrogen other)
  @ownership_types ~w(owned leased hired attached partner_owned other)
  @statuses ~w(active inactive maintenance retired blocked)

  schema "vehicles" do
    belongs_to :vehicle_type, VehicleType

    field :registration_number, :string
    field :display_name, :string
    field :make, :string
    field :model, :string
    field :variant, :string
    field :manufacture_year, :integer
    field :color, :string
    field :fuel_type, :string
    field :seating_capacity, :integer
    field :load_capacity_kg, :decimal
    field :ownership_type, :string, default: "owned"
    field :owner_name, :string
    field :chassis_number, :string
    field :engine_number, :string
    field :status, :string, default: "active"
    field :notes, :string
    field :metadata, :map, default: %{}

    field :deleted_at, :utc_datetime
    field :deleted_by_id, :id
    field :purge_after, :utc_datetime
    field :created_by_id, :id
    field :updated_by_id, :id

    has_many :person_assignments, PersonAssignment
    has_many :devices, Device
    has_many :documents, Document
    has_many :trips, Trip
    has_one :current_location, CurrentLocation

    timestamps(type: :utc_datetime)
  end

  def changeset(vehicle, attrs) do
    vehicle
    |> cast(attrs, [
      :vehicle_type_id,
      :registration_number,
      :display_name,
      :make,
      :model,
      :variant,
      :manufacture_year,
      :color,
      :fuel_type,
      :seating_capacity,
      :load_capacity_kg,
      :ownership_type,
      :owner_name,
      :chassis_number,
      :engine_number,
      :status,
      :notes,
      :metadata,
      :created_by_id,
      :updated_by_id
    ])
    |> update_change(:registration_number, &normalize_registration/1)
    |> update_change(:chassis_number, &normalize_optional_code/1)
    |> update_change(:engine_number, &normalize_optional_code/1)
    |> validate_required([:vehicle_type_id, :registration_number, :ownership_type, :status])
    |> validate_length(:registration_number, min: 4, max: 32)
    |> validate_length(:display_name, max: 120)
    |> validate_length(:notes, max: 5_000)
    |> validate_inclusion(:fuel_type, @fuel_types)
    |> validate_inclusion(:ownership_type, @ownership_types)
    |> validate_inclusion(:status, @statuses)
    |> validate_number(:manufacture_year,
      greater_than_or_equal_to: 1950,
      less_than_or_equal_to: 2100
    )
    |> validate_number(:seating_capacity, greater_than: 0, less_than_or_equal_to: 250)
    |> validate_number(:load_capacity_kg, greater_than_or_equal_to: 0)
    |> foreign_key_constraint(:vehicle_type_id)
    |> unique_constraint(:registration_number, name: :vehicles_registration_number_active_index)
    |> unique_constraint(:chassis_number, name: :vehicles_chassis_number_active_index)
  end

  defp normalize_registration(value) when is_binary(value) do
    value
    |> String.trim()
    |> String.upcase()
    |> String.replace(~r/\s+/, "")
  end

  defp normalize_registration(value), do: value

  defp normalize_optional_code(value) when is_binary(value) do
    case value |> String.trim() |> String.upcase() do
      "" -> nil
      normalized -> normalized
    end
  end

  defp normalize_optional_code(value), do: value
end
