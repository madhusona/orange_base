defmodule OrangeBaseWeb.Plugs.ModuleEnabled do
  import Plug.Conn
  import Ecto.Query

  alias OrangeBase.Repo
  alias OrangeBase.Modules.Module, as: AppModule
  alias OrangeBase.Modules.TenantModule
  alias OrangeBaseWeb.APIResponse

  def init(module_code), do: module_code

  def call(conn, module_code) do
    current_user = conn.assigns[:current_user]

    tenant_id =
      current_user && current_user.tenant_id

    enabled? =
      tenant_id &&
        from(tm in TenantModule,
          join: m in AppModule,
          on: m.id == tm.module_id,
          where:
            tm.tenant_id == ^tenant_id and
              m.code == ^module_code and
              m.enabled == true and
              tm.enabled == true,
          select: true,
          limit: 1
        )
        |> Repo.one(prefix: "public")

    if enabled? do
      conn
    else
      conn
      |> APIResponse.error("module_disabled", "Module disabled for this tenant", :forbidden)
      |> halt()
    end
  end
end
