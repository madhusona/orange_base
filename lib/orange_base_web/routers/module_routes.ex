defmodule OrangeBaseWeb.Routers.ModuleRoutes do
  defmacro module_routes do
    quote do
      pipeline :modules_read do
        plug OrangeBaseWeb.Plugs.RequirePermission, "modules.read"
      end

      pipeline :modules_manage do
        plug OrangeBaseWeb.Plugs.RequirePermission, "modules.manage"
      end

      scope "/api/modules", OrangeBaseWeb.API.Modules do
        pipe_through [:api, :api_auth, :modules_read]
        get "/", ModuleController, :index
        get "/:id", ModuleController, :show
      end

      scope "/api/modules", OrangeBaseWeb.API.Modules do
        pipe_through [:api, :api_auth, :modules_manage]

        post "/", ModuleController, :create
        put "/:id", ModuleController, :update
        patch "/:id", ModuleController, :update
        post "/:id/enable", ModuleController, :enable
        post "/:id/disable", ModuleController, :disable

        post "/:id/enable-for-tenant", ModuleController, :enable_for_tenant
        post "/:id/disable-for-tenant", ModuleController, :disable_for_tenant
      end
    end
  end
end
