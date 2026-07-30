defmodule OrangeBaseWeb.Routers.TenantRoutes do
  defmacro tenant_routes do
    quote do
      pipeline :tenants_read do
        plug OrangeBaseWeb.Plugs.RequirePermission, "tenants.read"
      end

      pipeline :tenants_create do
        plug OrangeBaseWeb.Plugs.RequirePermission, "tenants.create"
      end

      pipeline :tenants_delete do
        plug OrangeBaseWeb.Plugs.RequirePermission, "tenants.delete"
      end

      # Tenant administration is global and always operates in the public
      # schema. Do not add :set_tenant to these pipelines.
      scope "/api/tenants", OrangeBaseWeb.API.Tenants do
        pipe_through [:api, :api_auth, :tenants_read]

        get "/", TenantController, :index
        get "/:id", TenantController, :show
      end

      scope "/api/tenants", OrangeBaseWeb.API.Tenants do
        pipe_through [:api, :api_auth, :tenants_create]

        post "/", TenantController, :create
      end

      scope "/api/tenants", OrangeBaseWeb.API.Tenants do
        pipe_through [:api, :api_auth, :tenants_delete]

        delete "/:id", TenantController, :delete
      end
    end
  end
end
