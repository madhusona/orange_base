defmodule OrangeBaseWeb.Routers.NotificationRoutes do
  defmacro notification_routes do
    quote do
      # No special permission: every authenticated user reads their own.
      scope "/api/notifications", OrangeBaseWeb.API.Notifications do
        pipe_through [:api, :api_auth]
        get "/", NotificationController, :index
        post "/read-all", NotificationController, :mark_all_read
        get "/:id", NotificationController, :show
        post "/:id/read", NotificationController, :mark_read
        delete "/:id", NotificationController, :delete
      end
    end
  end
end
