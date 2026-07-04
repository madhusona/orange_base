defmodule OrangeBaseWeb.Routers.RoleRoutes do
  defmacro role_routes do
    quote do
      pipeline :roles_read do
        plug OrangeBaseWeb.Plugs.RequirePermission, "roles.read"
      end

      pipeline :roles_write do
        plug OrangeBaseWeb.Plugs.RequirePermission, "roles.write"
      end

      scope "/api/roles", OrangeBaseWeb.API.Roles do
        pipe_through [:api, :api_auth, :roles_read]
        get "/", RoleController, :index
        get "/:id", RoleController, :show
      end

      scope "/api/roles", OrangeBaseWeb.API.Roles do
        pipe_through [:api, :api_auth, :roles_write]
        post "/", RoleController, :create
        put "/:id", RoleController, :update
        patch "/:id", RoleController, :update
        delete "/:id", RoleController, :delete
        put "/:id/permissions", RoleController, :set_permissions
        post "/:id/users/:user_id", RoleController, :assign_user
        delete "/:id/users/:user_id", RoleController, :remove_user
      end
    end
  end
end
