defmodule OrangeBase.LanguageCoach.Programme do
  use Ecto.Schema
  import Ecto.Changeset

  schema "language_coach_programmes" do
    field :code, :string
    field :name, :string
    field :description, :string
    field :difficulty_level, :string, default: "beginner"
    field :system_instruction, :string
    field :is_active, :boolean, default: true
    field :settings, :map, default: %{}
    timestamps(type: :utc_datetime)
  end

  def changeset(record, attrs) do
    record
    |> cast(attrs, [
      :code,
      :name,
      :description,
      :difficulty_level,
      :system_instruction,
      :is_active,
      :settings
    ])
    |> validate_required([:code, :name, :system_instruction])
    |> validate_format(:code, ~r/^[a-z][a-z0-9_]*$/)
    |> unique_constraint(:code)
  end
end
