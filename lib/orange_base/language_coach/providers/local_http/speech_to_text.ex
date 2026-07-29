defmodule OrangeBase.LanguageCoach.Providers.LocalHttp.SpeechToText do
  @behaviour OrangeBase.LanguageCoach.Providers.SpeechToText
  alias OrangeBase.LanguageCoach.Providers.LocalHttp.Client

  @impl true
  def transcribe(audio, opts) do
    fields = [
      file:
        {audio,
         filename: opts[:filename] || "speech.webm",
         content_type: opts[:content_type] || "audio/webm"},
      model: opts.model,
      language: opts[:language] || "en"
    ]

    with {:ok, %{"text" => text} = response} <- Client.post_multipart("/v1/transcribe", fields) do
      {:ok, %{text: text, request_id: response["request_id"]}}
    end
  end
end
