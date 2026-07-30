defmodule OrangeBaseWeb.API.Tenants.TenantController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.{Audit, Tenants}
  alias OrangeBase.Tenants.Tenant
  alias OrangeBaseWeb.OpenApi.Operations.TenantOperation

  action_fallback OrangeBaseWeb.FallbackController

  def open_api_operation(action), do: TenantOperation.operation(action)

  def index(conn, params) do
    render(conn, :index, page: Tenants.list_tenants(params))
  end

  def show(conn, %{"id" => id}) do
    render(conn, :show, tenant: Tenants.get_tenant!(id))
  end

  def create(conn, %{"tenant" => params}) do
    with {:ok, %Tenant{} = tenant} <- Tenants.create_tenant(params) do
      audit(conn, "create", tenant)

      conn
      |> put_status(:created)
      |> render(:show, tenant: tenant)
    end
  end

  def delete(conn, %{"id" => id}) do
    tenant = Tenants.get_tenant!(id)

    with {:ok, %Tenant{} = tenant} <-
           Tenants.delete_tenant(tenant, conn.assigns.current_user) do
      audit(conn, "delete", tenant)
      send_resp(conn, :no_content, "")
    end
  end

  defp audit(conn, action, %Tenant{id: id}) do
    Audit.log_from_conn(conn, %{
      action: action,
      module: "tenants",
      entity: "tenant",
      entity_id: to_string(id)
    })
  end
end
