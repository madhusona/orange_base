defmodule OrangeBase.LanguageCoach.Providers.LocalHttp.TextToSpeech do
  @behaviour OrangeBase.LanguageCoach.Providers.TextToSpeech
  alias OrangeBase.LanguageCoach.Providers.LocalHttp.Client

  @impl true
  def synthesize(text, opts) do
    with {:ok, %{"audio_base64" => audio} = response} <-
           Client.post_json("/v1/speech", %{model: opts.model, voice: opts[:voice], input: text}),
         {:ok, binary} <- Base.decode64(audio) do
      {:ok,
       %{
         binary: binary,
         content_type: response["content_type"] || "audio/mpeg",
         extension: response["extension"] || ".mp3",
         request_id: response["request_id"]
       }}
    end
  end
end
