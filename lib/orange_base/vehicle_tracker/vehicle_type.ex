defmodule OrangeBase.VehicleTracker.VehicleType do
  use Ecto.Schema
  import Ecto.Changeset

  @categories ~w(passenger goods emergency service mixed other)

  schema "vehicle_types" do
    field :code, :string
    field :name, :string
    field :category, :string, default: "passenger"
    field :active, :boolean, default: true
    field :metadata, :map, default: %{}
    field :created_by_id, :id
    field :updated_by_id, :id

    timestamps(type: :utc_datetime)
  end

  def changeset(vehicle_type, attrs) do
    vehicle_type
    |> cast(attrs, [:code, :name, :category, :active, :metadata, :created_by_id, :updated_by_id])
    |> update_change(:code, &normalize_code/1)
    |> validate_required([:code, :name, :category, :active])
    |> validate_format(:code, ~r/^[a-z][a-z0-9_]{1,48}$/)
    |> validate_length(:name, min: 2, max: 100)
    |> validate_inclusion(:category, @categories)
    |> unique_constraint(:code)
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
