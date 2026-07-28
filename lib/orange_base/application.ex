defmodule OrangeBase.Application do
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      OrangeBaseWeb.Telemetry,
      OrangeBase.Repo,
      {DNSCluster, query: Application.get_env(:orange_base, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: OrangeBase.PubSub},
      {Oban, Application.fetch_env!(:orange_base, Oban)},
      OrangeBaseWeb.Endpoint
    ]

    opts = [strategy: :one_for_one, name: OrangeBase.Supervisor]
    Supervisor.start_link(children, opts)
  end

  @impl true
  def config_change(changed, _new, removed) do
    OrangeBaseWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
