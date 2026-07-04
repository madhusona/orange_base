defmodule OrangeBaseWeb.Plugs.RequireModuleEnabled do
  import Plug.Conn
  import Phoenix.Controller

  alias OrangeBase.Repo
  alias OrangeBase.Modules.Module

  def init(module_code), do: module_code

  def call(conn, module_code) do
    case Repo.get_by(Module, code: module_code, enabled: true) do
      nil ->
        conn
        |> put_status(:service_unavailable)
        |> json(%{error: "Module disabled"})
        |> halt()

      _module ->
        conn
    end
  end
end
