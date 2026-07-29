defmodule OrangeBase.LanguageCoach.Providers.OpenAI.TextToSpeech do
  @behaviour OrangeBase.LanguageCoach.Providers.TextToSpeech
  alias OrangeBase.LanguageCoach.Providers.OpenAI.Client

  @impl true
  def synthesize(text, opts) do
    body = %{
      model: opts.model,
      voice: opts[:voice] || "marin",
      input: text,
      response_format: "mp3",
      instructions: "Speak warmly, slowly and clearly for a child learning English."
    }

    with {:ok, %{binary: binary, request_id: request_id}} <-
           Client.post_binary("/audio/speech", body) do
      {:ok,
       %{binary: binary, content_type: "audio/mpeg", extension: ".mp3", request_id: request_id}}
    end
  end
end
