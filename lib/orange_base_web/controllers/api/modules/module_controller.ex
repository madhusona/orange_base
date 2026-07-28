defmodule OrangeBaseWeb.API.Modules.ModuleController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.{Modules, Audit}
  alias OrangeBase.Modules.Module
  alias OrangeBaseWeb.OpenApi.Operations.ModuleOperation

  action_fallback OrangeBaseWeb.FallbackController

  def open_api_operation(action) do
    ModuleOperation.operation(action)
  end

  def index(conn, params) do
    render(conn, :index, page: Modules.list_modules(params))
  end

  def show(conn, %{"id" => id}) do
    render(conn, :show, module: Modules.get_module!(id))
  end

  def create(conn, %{"module" => params}) do
    with {:ok, %Module{} = module} <- Modules.create_module(params, conn.assigns.current_user) do
      audit(conn, "create", module)

      conn
      |> put_status(:created)
      |> render(:show, module: module)
    end
  end

  def update(conn, %{"id" => id, "module" => params}) do
    module = Modules.get_module!(id)

    with {:ok, %Module{} = module} <-
           Modules.update_module(module, params, conn.assigns.current_user) do
      audit(conn, "update", module)
      render(conn, :show, module: module)
    end
  end

  def enable(conn, %{"id" => id}), do: toggle(conn, id, true, "enable")
  def disable(conn, %{"id" => id}), do: toggle(conn, id, false, "disable")

  defp toggle(conn, id, enabled, action) do
    module = Modules.get_module!(id)

    with {:ok, %Module{} = module} <-
           Modules.set_enabled(module, enabled, conn.assigns.current_user) do
      audit(conn, action, module)
      render(conn, :show, module: module)
    end
  end

  defp audit(conn, action, %Module{id: id}) do
    Audit.log_from_conn(conn, %{
      action: action,
      module: "modules",
      entity: "module",
      entity_id: to_string(id)
    })
  end

  def enable_for_tenant(conn, %{"id" => id}) do
    module = Modules.get_module!(id)
    current_user = conn.assigns.current_user

    with {:ok, tenant_module} <-
           Modules.enable_module_for_tenant(module, current_user.tenant_id, current_user) do
      json(conn, %{
        data: %{
          tenant_id: tenant_module.tenant_id,
          module_id: tenant_module.module_id,
          enabled: tenant_module.enabled
        }
      })
    end
  end

  def disable_for_tenant(conn, %{"id" => id}) do
    module = Modules.get_module!(id)
    current_user = conn.assigns.current_user

    with {:ok, tenant_module} <-
           Modules.disable_module_for_tenant(module, current_user.tenant_id, current_user) do
      json(conn, %{
        data: %{
          tenant_id: tenant_module.tenant_id,
          module_id: tenant_module.module_id,
          enabled: tenant_module.enabled
        }
      })
    end
  end
end
