defmodule OrangeBase.LanguageCoach.Providers.Tutor do
  @callback evaluate(map(), map()) :: {:ok, map()} | {:error, term()}
end
