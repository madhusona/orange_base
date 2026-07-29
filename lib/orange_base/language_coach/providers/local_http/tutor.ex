defmodule OrangeBase.LanguageCoach.Providers.LocalHttp.Tutor do
  @behaviour OrangeBase.LanguageCoach.Providers.Tutor
  alias OrangeBase.LanguageCoach.Providers.LocalHttp.Client

  @impl true
  def evaluate(input, opts) do
    with {:ok, %{"feedback" => feedback} = response} <-
           Client.post_json("/v1/evaluate", %{model: opts.model, input: input}) do
      {:ok, %{feedback: feedback, request_id: response["request_id"]}}
    end
  end
end
