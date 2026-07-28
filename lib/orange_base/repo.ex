defmodule OrangeBase.Repo do
  use Ecto.Repo,
    otp_app: :orange_base,
    adapter: Ecto.Adapters.Postgres

  @tenant_key {__MODULE__, :tenant}

  @doc "Set the tenant schema for the current process (request)."
  def put_tenant(schema) when is_binary(schema), do: Process.put(@tenant_key, schema)
  def put_tenant(nil), do: Process.delete(@tenant_key)

  @doc "Current tenant schema, or nil."
  def current_tenant, do: Process.get(@tenant_key)

  @impl true
  def prepare_query(_operation, query, opts) do
    cond do
      # caller pinned a prefix (e.g. shared tables) -> respect it
      opts[:prefix] || opts[:skip_tenant] ->
        {query, opts}

      # a tenant is set -> route this query into its schema
      schema = current_tenant() ->
        {query, Keyword.put(opts, :prefix, schema)}

      true ->
        {query, opts}
    end
  end
end
