defmodule OrangeBase.LanguageCoach.Session do
  use Ecto.Schema
  import Ecto.Changeset
  alias OrangeBase.LanguageCoach.{Learner, Programme, Turn}

  schema "language_coach_sessions" do
    belongs_to :learner, Learner
    belongs_to :programme, Programme
    has_many :turns, Turn
    field :status, :string, default: "active"
    field :started_at, :utc_datetime
    field :completed_at, :utc_datetime
    field :total_turns, :integer, default: 0
    field :duration_seconds, :integer, default: 0
    field :overall_score, :decimal
    field :metadata, :map, default: %{}
    field :created_by_id, :id
    timestamps(type: :utc_datetime)
  end

  def changeset(record, attrs) do
    record
    |> cast(attrs, [
      :learner_id,
      :programme_id,
      :status,
      :started_at,
      :completed_at,
      :total_turns,
      :duration_seconds,
      :overall_score,
      :metadata,
      :created_by_id
    ])
    |> validate_required([:learner_id, :programme_id, :status, :started_at])
    |> validate_inclusion(:status, ~w(active completed cancelled failed))
    |> foreign_key_constraint(:learner_id)
    |> foreign_key_constraint(:programme_id)
  end
end
