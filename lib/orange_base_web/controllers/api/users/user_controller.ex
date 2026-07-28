defmodule OrangeBaseWeb.API.Users.UserController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.{Users, Audit}
  alias OrangeBase.Accounts.User
  alias OrangeBaseWeb.OpenApi.Operations.UserOperation

  action_fallback OrangeBaseWeb.FallbackController

  def open_api_operation(action) do
    UserOperation.operation(action)
  end

  def index(conn, params) do
    page = Users.list_users(params)
    render(conn, :index, page: page)
  end

  def deleted(conn, params) do
    page = Users.list_deleted_users(params)
    render(conn, :index, page: page)
  end

  def show(conn, %{"id" => id}) do
    user = Users.get_user!(id)
    render(conn, :show, user: user)
  end

  def create(conn, %{"user" => user_params}) do
    current_user = conn.assigns.current_user

    with {:ok, %User{} = user} <- Users.create_user(user_params, current_user) do
      audit(conn, "create", user)

      conn
      |> put_status(:created)
      |> render(:show, user: user)
    end
  end

  def update(conn, %{"id" => id, "user" => user_params}) do
    current_user = conn.assigns.current_user
    user = Users.get_user!(id)

    with {:ok, %User{} = user} <- Users.update_user(user, user_params, current_user) do
      audit(conn, "update", user)
      render(conn, :show, user: user)
    end
  end

  def delete(conn, %{"id" => id}) do
    current_user = conn.assigns.current_user
    user = Users.get_user!(id)

    with {:ok, %User{}} <- Users.delete_user(user, current_user) do
      audit(conn, "delete", user)
      send_resp(conn, :no_content, "")
    end
  end

  def restore(conn, %{"id" => id}) do
    current_user = conn.assigns.current_user
    user = Users.get_deleted_user!(id)

    with {:ok, %User{} = user} <- Users.restore_user(user, current_user) do
      audit(conn, "restore", user)
      render(conn, :show, user: user)
    end
  end

  defp audit(conn, action, %User{id: id}) do
    Audit.log_from_conn(conn, %{
      action: action,
      module: "users",
      entity: "user",
      entity_id: to_string(id)
    })
  end
end
