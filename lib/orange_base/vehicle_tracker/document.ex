defmodule OrangeBase.VehicleTracker.Document do
  use Ecto.Schema
  import Ecto.Changeset

  alias OrangeBase.VehicleTracker.Vehicle

  @statuses ~w(valid expired pending not_applicable rejected)

  schema "vehicle_documents" do
    belongs_to :vehicle, Vehicle

    field :document_type, :string
    field :document_number, :string
    field :issued_on, :date
    field :expires_on, :date
    field :status, :string, default: "valid"
    field :notes, :string
    field :metadata, :map, default: %{}
    field :created_by_id, :id
    field :updated_by_id, :id

    timestamps(type: :utc_datetime)
  end

  def changeset(document, attrs) do
    document
    |> cast(attrs, [
      :vehicle_id,
      :document_type,
      :document_number,
      :issued_on,
      :expires_on,
      :status,
      :notes,
      :metadata,
      :created_by_id,
      :updated_by_id
    ])
    |> update_change(:document_type, &normalize_type/1)
    |> validate_required([:vehicle_id, :document_type, :status])
    |> validate_format(:document_type, ~r/^[a-z][a-z0-9_]{1,48}$/)
    |> validate_inclusion(:status, @statuses)
    |> validate_length(:notes, max: 2_000)
    |> validate_date_order()
    |> foreign_key_constraint(:vehicle_id)
  end

  defp validate_date_order(changeset) do
    issued = get_field(changeset, :issued_on)
    expires = get_field(changeset, :expires_on)

    if issued && expires && Date.before?(expires, issued) do
      add_error(changeset, :expires_on, "must be on or after issued_on")
    else
      changeset
    end
  end

  defp normalize_type(value) when is_binary(value) do
    value
    |> String.trim()
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9_]+/, "_")
    |> String.trim("_")
  end

  defp normalize_type(value), do: value
end
