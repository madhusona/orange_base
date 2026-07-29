defmodule OrangeBaseWeb.API.LanguageCoach.TurnJSON do
  def show(%{turn: t}),
    do: %{
      data:
        Map.take(t, [
          :id,
          :session_id,
          :turn_number,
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
          :inserted_at,
          :updated_at
        ])
    }
end
