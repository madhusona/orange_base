defmodule OrangeBase.Logging do
  @moduledoc "Persistent API request logging. Technical logs should still use Elixir Logger."

  alias OrangeBase.Repo
  alias OrangeBase.Logging.ApiRequestLog

  def create_api_request_log(attrs) do
    %ApiRequestLog{}
    |> ApiRequestLog.changeset(attrs)
    |> Repo.insert()
  end
end
