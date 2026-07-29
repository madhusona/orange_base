defmodule OrangeBase.LanguageCoach.Learner do
  use Ecto.Schema
  import Ecto.Changeset

  @levels ~w(pre_beginner beginner elementary intermediate upper_intermediate)
  @age_groups ~w(5_to_7 8_to_10 11_to_13 14_to_17 adult)

  schema "language_coach_learners" do
    field :user_id, :id
    field :display_name, :string
    field :age_group, :string
    field :native_language, :string
    field :english_level, :string, default: "beginner"
    field :preferred_voice, :string
    field :status, :string, default: "active"
    field :settings, :map, default: %{}
    field :created_by_id, :id
    field :updated_by_id, :id
    field :deleted_at, :utc_datetime
    field :deleted_by_id, :id
    field :purge_after, :utc_datetime
    timestamps(type: :utc_datetime)
  end

  def changeset(record, attrs) do
    record
    |> cast(attrs, [
      :user_id,
      :display_name,
      :age_group,
      :native_language,
      :english_level,
      :preferred_voice,
      :status,
      :settings,
      :created_by_id,
      :updated_by_id
    ])
    |> validate_required([:user_id, :display_name, :age_group, :english_level])
    |> validate_inclusion(:age_group, @age_groups)
    |> validate_inclusion(:english_level, @levels)
    |> validate_inclusion(:status, ~w(active inactive))
    |> unique_constraint(:user_id)
  end
end
