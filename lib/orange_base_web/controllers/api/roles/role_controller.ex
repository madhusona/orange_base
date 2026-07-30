defmodule OrangeBaseWeb.API.Roles.RoleController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.{Roles, Audit}
  alias OrangeBase.Accounts.Role
  alias OrangeBaseWeb.OpenApi.Operations.RoleOperation

  action_fallback OrangeBaseWeb.FallbackController

  def open_api_operation(action) do
    RoleOperation.operation(action)
  end

  def index(conn, params) do
    render(conn, :index, page: Roles.list_roles(params))
  end

  def show(conn, %{"id" => id}) do
    role = Roles.get_role!(id)
    render(conn, :show, role: role, permissions: Roles.list_role_permissions(role))
  end

  def create(conn, %{"role" => params}) do
    with {:ok, %Role{} = role} <- Roles.create_role(params, conn.assigns.current_user) do
      audit(conn, "create", role)

      conn
      |> put_status(:created)
      |> render(:show, role: role, permissions: [])
    end
  end

  def update(conn, %{"id" => id, "role" => params}) do
    role = Roles.get_role!(id)

    with {:ok, %Role{} = role} <- Roles.update_role(role, params, conn.assigns.current_user) do
      audit(conn, "update", role)
      render(conn, :show, role: role, permissions: Roles.list_role_permissions(role))
    end
  end

  def delete(conn, %{"id" => id}) do
    role = Roles.get_role!(id)

    with {:ok, _} <- Roles.delete_role(role) do
      audit(conn, "delete", role)
      send_resp(conn, :no_content, "")
    end
  end

  # PUT /api/roles/:id/permissions   body: {"permission_ids": [1,2,3]}
  def set_permissions(conn, %{"id" => id, "permission_ids" => ids}) do
    role = Roles.get_role!(id)

    with {:ok, permissions} <- Roles.set_role_permissions(role, ids, conn.assigns.current_user) do
      audit(conn, "set_permissions", role)
      render(conn, :show, role: role, permissions: permissions)
    end
  end

  # POST /api/roles/:id/users/:user_id     assign role to user
  def assign_user(conn, %{"id" => role_id, "user_id" => user_id}) do
    with {:ok, _} <- Roles.assign_role_to_user(user_id, role_id) do
      audit(conn, "assign_user", %Role{id: role_id})
      send_resp(conn, :no_content, "")
    end
  end

  # DELETE /api/roles/:id/users/:user_id
  def remove_user(conn, %{"id" => role_id, "user_id" => user_id}) do
    {:ok, _count} = Roles.remove_role_from_user(user_id, role_id)
    audit(conn, "remove_user", %Role{id: role_id})
    send_resp(conn, :no_content, "")
  end

  defp audit(conn, action, %Role{id: id}) do
    Audit.log_from_conn(conn, %{
      action: action,
      module: "roles",
      entity: "role",
      entity_id: to_string(id)
    })
  end
end
