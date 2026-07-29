defmodule OrangeBase.LanguageCoach.Processor do
  alias OrangeBase.{Attachments, Repo}
  alias OrangeBase.LanguageCoach.{ProviderRegistry, Turn}

  def process(%Turn{} = turn, settings) do
    prefix = tenant_prefix!()
    turn = Repo.preload(turn, [session: [:learner, :programme]], prefix: prefix)
    attachment = Attachments.get!(turn.audio_attachment_id)

    with {:ok, audio} <- Attachments.download(attachment),
         {:ok, stt, stt_used} <-
           call_with_fallback(:stt, settings, audio, %{
             filename: attachment.filename,
             content_type: attachment.content_type,
             language: "en"
           }),
         {:ok, tutor, tutor_used} <-
           call_with_fallback(:tutor, settings, tutor_input(turn, stt.text), %{}),
         speech_text <- response_text(tutor.feedback),
         {:ok, tts, tts_used} <-
           call_with_fallback(:tts, settings, speech_text, %{
             voice: effective_tts_voice(settings, turn.session.learner)
           }),
         {:ok, response_attachment} <-
           Attachments.attach(
             "language_coach_turn_response",
             turn.id,
             %{
               binary: tts.binary,
               filename: "coach-response-#{turn.id}#{tts.extension}",
               content_type: tts.content_type
             },
             nil
           ) do
      feedback = tutor.feedback

      turn
      |> Turn.changeset(%{
        transcript: stt.text,
        result: feedback["result"],
        corrected_sentence: feedback["corrected_sentence"],
        simple_explanation: feedback["simple_explanation"],
        encouragement: feedback["encouragement"],
        next_question: feedback["next_question"],
        grammar_score: feedback["grammar_score"],
        vocabulary_score: feedback["vocabulary_score"],
        fluency_score: feedback["fluency_score"],
        relevance_score: feedback["relevance_score"],
        detected_errors: feedback["detected_errors"] || [],
        response_audio_attachment_id: response_attachment.id,
        processing_status: "completed",
        configuration_version_used: settings.configuration_version,
        stt_provider_used: stt_used.provider,
        stt_model_used: stt_used.model,
        tutor_provider_used: tutor_used.provider,
        tutor_model_used: tutor_used.model,
        tts_provider_used: tts_used.provider,
        tts_model_used: tts_used.model,
        provider_request_ids: %{
          "stt" => stt[:request_id],
          "tutor" => tutor[:request_id],
          "tts" => tts[:request_id]
        }
      })
      |> Repo.update(prefix: prefix)
    end
  end

  defp effective_tts_voice(settings, learner) do
    case settings.tts_provider do
      "local_http" ->
        local_voice =
          learner.settings
          |> Kernel.||(%{})
          |> get_in(["tts_voices", "local_http"])

        local_voice || settings.tts_voice

      "openai" ->
        openai_voice =
          learner.settings
          |> Kernel.||(%{})
          |> get_in(["tts_voices", "openai"])

        openai_voice ||
          learner.preferred_voice ||
          settings.tts_voice

      _ ->
        settings.tts_voice
    end
  end

  defp call_with_fallback(kind, settings, input, extra_opts) do
    {provider, model, fallback_provider, fallback_model} = configuration(kind, settings)

    case call(kind, provider, model, input, extra_opts) do
      {:ok, result} ->
        {:ok, result, %{provider: provider, model: model}}

      {:error, primary_error} ->
        if settings.fallback_enabled && is_binary(fallback_provider) &&
             is_binary(fallback_model) do
          case call(kind, fallback_provider, fallback_model, input, extra_opts) do
            {:ok, result} ->
              {:ok, result, %{provider: fallback_provider, model: fallback_model}}

            {:error, fallback_error} ->
              {:error, {:providers_failed, primary_error, fallback_error}}
          end
        else
          {:error, primary_error}
        end
    end
  end

  defp call(kind, provider, model, input, extra_opts) do
    module = ProviderRegistry.fetch!(kind, provider)
    opts = Map.merge(extra_opts, %{model: model})

    case kind do
      :stt -> module.transcribe(input, opts)
      :tutor -> module.evaluate(input, opts)
      :tts -> module.synthesize(input, opts)
    end
  end

  defp configuration(:stt, settings) do
    {
      settings.stt_provider,
      settings.stt_model,
      settings.stt_fallback_provider,
      settings.stt_fallback_model
    }
  end

  defp configuration(:tutor, settings) do
    {
      settings.tutor_provider,
      settings.tutor_model,
      settings.tutor_fallback_provider,
      settings.tutor_fallback_model
    }
  end

  defp configuration(:tts, settings) do
    {
      settings.tts_provider,
      settings.tts_model,
      settings.tts_fallback_provider,
      settings.tts_fallback_model
    }
  end

  defp tutor_input(turn, transcript) do
    %{
      transcript: transcript,
      age_group: turn.session.learner.age_group,
      english_level: turn.session.learner.english_level,
      current_question: turn.session.metadata["current_question"],
      system_instruction: turn.session.programme.system_instruction
    }
  end

  defp response_text(feedback) do
    [
      feedback["encouragement"],
      feedback["corrected_sentence"],
      feedback["simple_explanation"],
      feedback["next_question"]
    ]
    |> Enum.reject(&(&1 in [nil, ""]))
    |> Enum.join(" ")
  end

  defp tenant_prefix! do
    case Repo.current_tenant() do
      prefix when is_binary(prefix) and prefix != "" -> prefix
      _ -> raise "Language Coach tenant schema is not set"
    end
  end
end
