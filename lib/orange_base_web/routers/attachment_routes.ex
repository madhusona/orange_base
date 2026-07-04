defmodule OrangeBaseWeb.Routers.AttachmentRoutes do
  defmacro attachment_routes do
    quote do
      pipeline :attachments_read do
        plug OrangeBaseWeb.Plugs.RequirePermission, "attachments.read"
      end

      pipeline :attachments_write do
        plug OrangeBaseWeb.Plugs.RequirePermission, "attachments.write"
      end

      scope "/api/attachments", OrangeBaseWeb.API.Attachments do
        pipe_through [:api, :api_auth, :attachments_read]
        get "/", AttachmentController, :index
        get "/:id", AttachmentController, :show
        get "/:id/download", AttachmentController, :download
      end

      scope "/api/attachments", OrangeBaseWeb.API.Attachments do
        pipe_through [:api, :api_auth, :attachments_write]
        post "/", AttachmentController, :create
        delete "/:id", AttachmentController, :delete
      end
    end
  end
end
