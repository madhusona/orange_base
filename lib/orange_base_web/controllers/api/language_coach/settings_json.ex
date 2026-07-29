defmodule OrangeBaseWeb.API.LanguageCoach.SettingsJSON do
  def show(%{settings: s}), do: %{data: data(s)}

  defp data(s),
    do:
      Map.take(s, [
        :id,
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
        :configuration_version,
        :settings,
        :inserted_at,
        :updated_at
      ])
end
