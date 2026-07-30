defmodule OrangeBaseWeb.API.Permissions.PermissionController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.{Permissions, Audit}
  alias OrangeBase.Accounts.Permission
  alias OrangeBaseWeb.OpenApi.Operations.PermissionOperation

  action_fallback OrangeBaseWeb.FallbackController

  def open_api_operation(action) do
    PermissionOperation.operation(action)
  end

  def index(conn, params) do
    render(conn, :index, page: Permissions.list_permissions(params))
  end

  def show(conn, %{"id" => id}) do
    render(conn, :show, permission: Permissions.get_permission!(id))
  end

  def create(conn, %{"permission" => params}) do
    with {:ok, %Permission{} = permission} <-
           Permissions.create_permission(params, conn.assigns.current_user) do
      audit(conn, "create", permission)

      conn
      |> put_status(:created)
      |> render(:show, permission: permission)
    end
  end

  def update(conn, %{"id" => id, "permission" => params}) do
    permission = Permissions.get_permission!(id)

    with {:ok, %Permission{} = permission} <-
           Permissions.update_permission(permission, params, conn.assigns.current_user) do
      audit(conn, "update", permission)
      render(conn, :show, permission: permission)
    end
  end

  def delete(conn, %{"id" => id}) do
    permission = Permissions.get_permission!(id)

    with {:ok, %Permission{}} <- Permissions.delete_permission(permission) do
      audit(conn, "delete", permission)
      send_resp(conn, :no_content, "")
    end
  end

  defp audit(conn, action, %Permission{id: id}) do
    Audit.log_from_conn(conn, %{
      action: action,
      module: "permissions",
      entity: "permission",
      entity_id: to_string(id)
    })
  end
end
