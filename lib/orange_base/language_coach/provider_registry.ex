defmodule OrangeBase.LanguageCoach.ProviderRegistry do
  @moduledoc "Maps provider codes stored in tenant settings to provider modules."

  @providers %{
    stt: %{
      "openai" => OrangeBase.LanguageCoach.Providers.OpenAI.SpeechToText,
      "local_http" => OrangeBase.LanguageCoach.Providers.LocalHttp.SpeechToText
    },
    tutor: %{
      "openai" => OrangeBase.LanguageCoach.Providers.OpenAI.Tutor,
      "local_http" => OrangeBase.LanguageCoach.Providers.LocalHttp.Tutor
    },
    tts: %{
      "openai" => OrangeBase.LanguageCoach.Providers.OpenAI.TextToSpeech,
      "local_http" => OrangeBase.LanguageCoach.Providers.LocalHttp.TextToSpeech
    }
  }

  def fetch!(kind, provider) do
    get_in(@providers, [kind, provider]) ||
      raise ArgumentError, "unsupported #{kind} provider: #{inspect(provider)}"
  end
end
