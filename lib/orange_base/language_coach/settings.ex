defmodule OrangeBase.LanguageCoach.Settings do
  use Ecto.Schema
  import Ecto.Changeset

  @providers ~w(openai local_http)

  schema "language_coach_settings" do
    field :stt_provider, :string, default: "openai"
    field :stt_model, :string, default: "gpt-4o-mini-transcribe"
    field :stt_fallback_provider, :string
    field :stt_fallback_model, :string
    field :tutor_provider, :string, default: "openai"
    field :tutor_model, :string, default: "gpt-4.1-mini"
    field :tutor_fallback_provider, :string
    field :tutor_fallback_model, :string
    field :tts_provider, :string, default: "openai"
    field :tts_model, :string, default: "gpt-4o-mini-tts"
    field :tts_fallback_provider, :string
    field :tts_fallback_model, :string
    field :tts_voice, :string, default: "marin"
    field :fallback_enabled, :boolean, default: true
    field :maximum_audio_seconds, :integer, default: 60
    field :maximum_session_turns, :integer, default: 20
    field :audio_retention_days, :integer, default: 30
    field :configuration_version, :integer, default: 1
    field :settings, :map, default: %{}
    field :created_by_id, :id
    field :updated_by_id, :id
    timestamps(type: :utc_datetime)
  end

  def changeset(record, attrs) do
    record
    |> cast(attrs, [
      :stt_provider,
      :stt_model,
      :stt_fallback_provider,
      :stt_fallback_model,
      :tutor_provider,
      :tutor_model,
      :tutor_fallback_provider,
      :tutor_fallback_model,
      :tts_provider,
      :tts_model,
      :tts_fallback_provider,
      :tts_fallback_model,
      :tts_voice,
      :fallback_enabled,
      :maximum_audio_seconds,
      :maximum_session_turns,
      :audio_retention_days,
      :settings,
      :created_by_id,
      :updated_by_id
    ])
    |> validate_required([
      :stt_provider,
      :stt_model,
      :tutor_provider,
      :tutor_model,
      :tts_provider,
      :tts_model,
      :tts_voice
    ])
    |> validate_inclusion(:stt_provider, @providers)
    |> validate_inclusion(:tutor_provider, @providers)
    |> validate_inclusion(:tts_provider, @providers)
    |> validate_number(:maximum_audio_seconds, greater_than: 0, less_than_or_equal_to: 300)
    |> validate_number(:maximum_session_turns, greater_than: 0, less_than_or_equal_to: 100)
    |> validate_number(:audio_retention_days, greater_than_or_equal_to: 0)
  end
end
