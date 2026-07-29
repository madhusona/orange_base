defmodule OrangeBase.LanguageCoach.Providers.OpenAI.SpeechToText do
  @behaviour OrangeBase.LanguageCoach.Providers.SpeechToText
  alias OrangeBase.LanguageCoach.Providers.OpenAI.Client

  @impl true
  def transcribe(audio, opts) do
    filename = opts[:filename] || "speech.webm"
    content_type = opts[:content_type] || "audio/webm"

    fields = [
      file: {audio, filename: filename, content_type: content_type},
      model: opts.model,
      language: opts[:language] || "en",
      response_format: "json"
    ]

    with {:ok, %{body: %{"text" => text}, request_id: request_id}} <-
           Client.post_audio("/audio/transcriptions", fields) do
      {:ok, %{text: text, request_id: request_id}}
    end
  end
end
