defmodule OrangeBaseWeb.Plugs.SetTenant do
  import Plug.Conn

  alias OrangeBase.{Repo, Tenants.Tenant}

  def init(opts), do: opts

  def call(%{assigns: %{current_user: %{tenant_id: tid}}} = conn, _opts)
      when not is_nil(tid) do
    case Repo.get(Tenant, tid, prefix: "public") do
      %Tenant{schema_name: schema, status: "active"} = tenant ->
        Repo.put_tenant(schema)

        conn
        |> assign(:tenant, tenant)
        |> assign(:tenant_schema, schema)

      _ ->
        forbid(conn)
    end
  end

  def call(conn, _opts), do: forbid(conn)

  defp forbid(conn) do
    conn
    |> put_resp_content_type("application/json")
    |> send_resp(:forbidden, ~s({"error":"tenant_not_resolved"}))
    |> halt()
  end
end
