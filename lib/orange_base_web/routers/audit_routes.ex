defmodule OrangeBaseWeb.Routers.AuditRoutes do
  defmacro audit_routes do
    quote do
      pipeline :audit_read do
        plug OrangeBaseWeb.Plugs.RequirePermission, "audit.read"
      end

      scope "/api/audit-logs", OrangeBaseWeb.API.Audit do
        pipe_through [:api, :api_auth, :audit_read]
        get "/", AuditController, :index
        get "/:id", AuditController, :show
      end
    end
  end
end
