defmodule OrangeBaseWeb.API.UserController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.Repo

  def me(conn, _params) do
    user = conn.assigns.current_user
    tenant = conn.assigns[:tenant]

    json(conn, %{
      id: user.id,
      email: user.email,
      name: user.name,
      tenant: %{
        id: tenant && tenant.id,
        name: tenant && tenant.name,
        schema: tenant && tenant.schema_name
      }
    })
  end
end
