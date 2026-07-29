defmodule OrangeBase.LanguageCoach.Providers.TextToSpeech do
  @callback synthesize(String.t(), map()) :: {:ok, map()} | {:error, term()}
end
