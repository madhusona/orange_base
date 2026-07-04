defmodule OrangeBaseWeb.Routers.PermissionRoutes do
  defmacro permission_routes do
    quote do
      pipeline :permissions_read do
        plug OrangeBaseWeb.Plugs.RequirePermission, "permissions.read"
      end

      pipeline :permissions_write do
        plug OrangeBaseWeb.Plugs.RequirePermission, "permissions.write"
      end

      scope "/api/permissions", OrangeBaseWeb.API.Permissions do
        pipe_through [:api, :api_auth, :permissions_read]
        get "/", PermissionController, :index
        get "/:id", PermissionController, :show
      end

      scope "/api/permissions", OrangeBaseWeb.API.Permissions do
        pipe_through [:api, :api_auth, :permissions_write]
        post "/", PermissionController, :create
        put "/:id", PermissionController, :update
        patch "/:id", PermissionController, :update
        delete "/:id", PermissionController, :delete
      end
    end
  end
end
