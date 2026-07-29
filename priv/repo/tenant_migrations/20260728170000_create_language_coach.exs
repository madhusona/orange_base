defmodule OrangeBase.Repo.TenantMigrations.CreateLanguageCoach do
  use Ecto.Migration

  def change do
    create table(:language_coach_settings) do
      add :stt_provider, :string, null: false, default: "openai"
      add :stt_model, :string, null: false, default: "gpt-4o-mini-transcribe"
      add :stt_fallback_provider, :string
      add :stt_fallback_model, :string
      add :tutor_provider, :string, null: false, default: "openai"
      add :tutor_model, :string, null: false, default: "gpt-4.1-mini"
      add :tutor_fallback_provider, :string
      add :tutor_fallback_model, :string
      add :tts_provider, :string, null: false, default: "openai"
      add :tts_model, :string, null: false, default: "gpt-4o-mini-tts"
      add :tts_fallback_provider, :string
      add :tts_fallback_model, :string
      add :tts_voice, :string, null: false, default: "marin"
      add :fallback_enabled, :boolean, null: false, default: true
      add :maximum_audio_seconds, :integer, null: false, default: 60
      add :maximum_session_turns, :integer, null: false, default: 20
      add :audio_retention_days, :integer, null: false, default: 30
      add :configuration_version, :integer, null: false, default: 1
      add :settings, :map, null: false, default: %{}
      add :created_by_id, :bigint
      add :updated_by_id, :bigint
      timestamps(type: :utc_datetime)
    end

    create table(:language_coach_learners) do
      add :user_id, :bigint, null: false
      add :display_name, :string, null: false
      add :age_group, :string, null: false
      add :native_language, :string
      add :english_level, :string, null: false, default: "beginner"
      add :preferred_voice, :string
      add :status, :string, null: false, default: "active"
      add :settings, :map, null: false, default: %{}
      add :created_by_id, :bigint
      add :updated_by_id, :bigint
      add :deleted_at, :utc_datetime
      add :deleted_by_id, :bigint
      add :purge_after, :utc_datetime
      timestamps(type: :utc_datetime)
    end
    create unique_index(:language_coach_learners, [:user_id], where: "deleted_at IS NULL")

    create table(:language_coach_programmes) do
      add :code, :string, null: false
      add :name, :string, null: false
      add :description, :text
      add :difficulty_level, :string, null: false, default: "beginner"
      add :system_instruction, :text, null: false
      add :is_active, :boolean, null: false, default: true
      add :settings, :map, null: false, default: %{}
      timestamps(type: :utc_datetime)
    end
    create unique_index(:language_coach_programmes, [:code])

    create table(:language_coach_sessions) do
      add :learner_id, references(:language_coach_learners, on_delete: :restrict), null: false
      add :programme_id, references(:language_coach_programmes, on_delete: :restrict), null: false
      add :status, :string, null: false, default: "active"
      add :started_at, :utc_datetime, null: false
      add :completed_at, :utc_datetime
      add :total_turns, :integer, null: false, default: 0
      add :duration_seconds, :integer, null: false, default: 0
      add :overall_score, :decimal
      add :metadata, :map, null: false, default: %{}
      add :created_by_id, :bigint
      timestamps(type: :utc_datetime)
    end
    create index(:language_coach_sessions, [:learner_id, :status])

    create table(:language_coach_turns) do
      add :session_id, references(:language_coach_sessions, on_delete: :delete_all), null: false
      add :turn_number, :integer, null: false
      add :speaker, :string, null: false, default: "learner"
      add :audio_attachment_id, :bigint, null: false
      add :response_audio_attachment_id, :bigint
      add :audio_duration_ms, :integer
      add :transcript, :text
      add :result, :string
      add :corrected_sentence, :text
      add :simple_explanation, :text
      add :encouragement, :text
      add :next_question, :text
      add :grammar_score, :integer
      add :vocabulary_score, :integer
      add :fluency_score, :integer
      add :pronunciation_score, :integer
      add :relevance_score, :integer
      add :detected_errors, {:array, :map}, null: false, default: []
      add :processing_status, :string, null: false, default: "queued"
      add :processing_error, :text
      add :stt_provider_used, :string
      add :stt_model_used, :string
      add :tutor_provider_used, :string
      add :tutor_model_used, :string
      add :tts_provider_used, :string
      add :tts_model_used, :string
      add :configuration_version_used, :integer
      add :provider_request_ids, :map, null: false, default: %{}
      add :metadata, :map, null: false, default: %{}
      timestamps(type: :utc_datetime)
    end
    create unique_index(:language_coach_turns, [:session_id, :turn_number])
    create index(:language_coach_turns, [:processing_status])
  end
end
