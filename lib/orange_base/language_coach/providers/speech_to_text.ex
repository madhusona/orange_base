defmodule OrangeBase.LanguageCoach.Providers.SpeechToText do
  @callback transcribe(binary(), map()) :: {:ok, map()} | {:error, term()}
end
