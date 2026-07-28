defmodule OrangeBaseWeb.Plugs.ModuleEnabled do
  import Plug.Conn

  alias OrangeBase.Repo
  alias OrangeBase.Modules.Module, as: AppModule
  alias OrangeBaseWeb.APIResponse

  def init(module_code), do: module_code

  def call(conn, module_code) do
    case Repo.get_by(AppModule, code: module_code, enabled: true) do
      nil ->
        conn
        |> APIResponse.error("module_disabled", "Module disabled", :forbidden)
        |> halt()

      _module ->
        conn
    end
  end
end
