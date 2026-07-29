defmodule OrangeBase.LanguageCoach.Turn do
  use Ecto.Schema
  import Ecto.Changeset
  alias OrangeBase.LanguageCoach.Session

  schema "language_coach_turns" do
    belongs_to :session, Session
    field :turn_number, :integer
    field :speaker, :string, default: "learner"
    field :audio_attachment_id, :id
    field :response_audio_attachment_id, :id
    field :audio_duration_ms, :integer
    field :transcript, :string
    field :result, :string
    field :corrected_sentence, :string
    field :simple_explanation, :string
    field :encouragement, :string
    field :next_question, :string
    field :grammar_score, :integer
    field :vocabulary_score, :integer
    field :fluency_score, :integer
    field :pronunciation_score, :integer
    field :relevance_score, :integer
    field :detected_errors, {:array, :map}, default: []
    field :processing_status, :string, default: "queued"
    field :processing_error, :string
    field :stt_provider_used, :string
    field :stt_model_used, :string
    field :tutor_provider_used, :string
    field :tutor_model_used, :string
    field :tts_provider_used, :string
    field :tts_model_used, :string
    field :configuration_version_used, :integer
    field :provider_request_ids, :map, default: %{}
    field :metadata, :map, default: %{}
    timestamps(type: :utc_datetime)
  end

  def changeset(record, attrs) do
    record
    |> cast(attrs, [
      :session_id,
      :turn_number,
      :speaker,
      :audio_attachment_id,
      :response_audio_attachment_id,
      :audio_duration_ms,
      :transcript,
      :result,
      :corrected_sentence,
      :simple_explanation,
      :encouragement,
      :next_question,
      :grammar_score,
      :vocabulary_score,
      :fluency_score,
      :pronunciation_score,
      :relevance_score,
      :detected_errors,
      :processing_status,
      :processing_error,
      :stt_provider_used,
      :stt_model_used,
      :tutor_provider_used,
      :tutor_model_used,
      :tts_provider_used,
      :tts_model_used,
      :configuration_version_used,
      :provider_request_ids,
      :metadata
    ])
    |> validate_required([:session_id, :turn_number, :audio_attachment_id, :processing_status])
    |> unique_constraint([:session_id, :turn_number])
  end
end
