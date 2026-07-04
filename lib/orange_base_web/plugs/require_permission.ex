# lib/avf_base_web/plugs/require_permission.ex

defmodule OrangeBaseWeb.Plugs.RequirePermission do
  import Plug.Conn

  alias OrangeBase.Accounts.RBAC

  def init(permission), do: permission

  def call(conn, permission) do
    user = conn.assigns[:current_user]

    if user && RBAC.can?(user, permission) do
      conn
    else
      conn
      |> put_resp_content_type("application/json")
      |> send_resp(403, Jason.encode!(%{error: "Permission denied"}))
      |> halt()
    end
  end
end
