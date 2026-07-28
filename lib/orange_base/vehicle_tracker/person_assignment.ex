defmodule OrangeBase.VehicleTracker.PersonAssignment do
  use Ecto.Schema
  import Ecto.Changeset

  alias OrangeBase.VehicleTracker.Vehicle

  @statuses ~w(active ended suspended)

  schema "vehicle_person_assignments" do
    belongs_to :vehicle, Vehicle

    # User is in public schema; do not declare belongs_to because tenant-prefix
    # preloading would otherwise look for a tenant-local users table.
    field :user_id, :id
    field :assignment_role, :string
    field :valid_from, :date
    field :valid_until, :date
    field :is_primary, :boolean, default: false
    field :status, :string, default: "active"
    field :shift_start, :time
    field :shift_end, :time
    field :notes, :string
    field :created_by_id, :id
    field :updated_by_id, :id

    timestamps(type: :utc_datetime)
  end

  def changeset(assignment, attrs) do
    assignment
    |> cast(attrs, [
      :vehicle_id,
      :user_id,
      :assignment_role,
      :valid_from,
      :valid_until,
      :is_primary,
      :status,
      :shift_start,
      :shift_end,
      :notes,
      :created_by_id,
      :updated_by_id
    ])
    |> update_change(:assignment_role, &normalize_role/1)
    |> validate_required([:vehicle_id, :user_id, :assignment_role, :valid_from, :status])
    |> validate_format(:assignment_role, ~r/^[a-z][a-z0-9_]{1,48}$/)
    |> validate_inclusion(:status, @statuses)
    |> validate_length(:notes, max: 2_000)
    |> validate_date_order()
    |> foreign_key_constraint(:vehicle_id)
    |> unique_constraint([:vehicle_id, :assignment_role],
      name: :vehicle_one_primary_person_per_role_index
    )
  end

  defp validate_date_order(changeset) do
    from = get_field(changeset, :valid_from)
    until = get_field(changeset, :valid_until)

    if from && until && Date.before?(until, from) do
      add_error(changeset, :valid_until, "must be on or after valid_from")
    else
      changeset
    end
  end

  defp normalize_role(value) when is_binary(value) do
    value
    |> String.trim()
    |> String.downcase()
    |> String.replace(~r/[^a-z0-9_]+/, "_")
    |> String.trim("_")
  end

  defp normalize_role(value), do: value
end
