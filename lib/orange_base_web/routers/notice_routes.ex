defmodule OrangeBaseWeb.Routers.NoticeRoutes do
  defmacro notice_routes do
    quote do
      pipeline :notices_module_enabled do
        plug OrangeBaseWeb.Plugs.ModuleEnabled, "notices"
      end

      pipeline :notices_read do
        plug OrangeBaseWeb.Plugs.RequirePermission, "notices.read"
      end

      pipeline :notices_create do
        plug OrangeBaseWeb.Plugs.RequirePermission, "notices.create"
      end

      pipeline :notices_update do
        plug OrangeBaseWeb.Plugs.RequirePermission, "notices.update"
      end

      pipeline :notices_delete do
        plug OrangeBaseWeb.Plugs.RequirePermission, "notices.delete"
      end

      pipeline :notices_restore do
        plug OrangeBaseWeb.Plugs.RequirePermission, "notices.restore"
      end

      scope "/api/notices", OrangeBaseWeb.API.Notices do
        pipe_through [:api, :api_auth, :set_tenant, :notices_module_enabled, :notices_read]

        get "/", NoticeController, :index
        get "/:id", NoticeController, :show
      end

      scope "/api/notices", OrangeBaseWeb.API.Notices do
        pipe_through [:api, :api_auth, :set_tenant, :notices_module_enabled, :notices_create]

        post "/", NoticeController, :create
      end

      scope "/api/notices", OrangeBaseWeb.API.Notices do
        pipe_through [:api, :api_auth, :set_tenant, :notices_module_enabled, :notices_update]

        put "/:id", NoticeController, :update
        patch "/:id", NoticeController, :update
      end

      scope "/api/notices", OrangeBaseWeb.API.Notices do
        pipe_through [:api, :api_auth, :set_tenant, :notices_module_enabled, :notices_delete]

        delete "/:id", NoticeController, :delete
      end

      scope "/api/notices", OrangeBaseWeb.API.Notices do
        pipe_through [:api, :api_auth, :set_tenant, :notices_module_enabled, :notices_restore]

        post "/:id/restore", NoticeController, :restore
      end
    end
  end
end
