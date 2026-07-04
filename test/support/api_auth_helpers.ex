defmodule OrangeBaseWeb.ApiAuthHelpers do
  @moduledoc """
  Helpers to build API-authenticated connections that pass through the real
  `Plugs.ApiAuth` (Guardian) and `Plugs.RequirePermission` (RBAC) pipeline.
  """

  import Plug.Conn

  alias OrangeBase.Accounts.Guardian

  @doc "Returns a conn carrying a valid Bearer token for `user`."
  def authed_conn(conn, user) do
    {:ok, token, _claims} = Guardian.encode_and_sign(user)

    conn
    |> put_req_header("authorization", "Bearer " <> token)
    |> put_req_header("accept", "application/json")
  end
end
