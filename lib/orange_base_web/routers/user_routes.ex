defmodule OrangeBaseWeb.Routers.UserRoutes do
  defmacro user_routes do
    quote do
      pipeline :users_read do
        plug OrangeBaseWeb.Plugs.RequirePermission, "users.read"
      end

      pipeline :users_create do
        plug OrangeBaseWeb.Plugs.RequirePermission, "users.create"
      end

      pipeline :users_update do
        plug OrangeBaseWeb.Plugs.RequirePermission, "users.update"
      end

      pipeline :users_delete do
        plug OrangeBaseWeb.Plugs.RequirePermission, "users.delete"
      end

      scope "/api/users", OrangeBaseWeb.API.Users do
        pipe_through [:api, :api_auth, :users_read]
        get "/", UserController, :index
        get "/deleted", UserController, :deleted
        get "/:id", UserController, :show
      end

      scope "/api/users", OrangeBaseWeb.API.Users do
        pipe_through [:api, :api_auth, :users_create]
        post "/", UserController, :create
      end

      scope "/api/users", OrangeBaseWeb.API.Users do
        pipe_through [:api, :api_auth, :users_update]
        put "/:id", UserController, :update
        patch "/:id", UserController, :update
        post "/:id/restore", UserController, :restore
      end

      scope "/api/users", OrangeBaseWeb.API.Users do
        pipe_through [:api, :api_auth, :users_delete]
        delete "/:id", UserController, :delete
      end
    end
  end
end
