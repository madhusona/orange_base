defmodule OrangeBaseWeb.Router do
  use OrangeBaseWeb, :router

  import OrangeBaseWeb.UserAuth
  import OrangeBaseWeb.Routers.NoticeRoutes
  import OrangeBaseWeb.Routers.UserRoutes
  import OrangeBaseWeb.Routers.RoleRoutes
  import OrangeBaseWeb.Routers.PermissionRoutes
  import OrangeBaseWeb.Routers.ModuleRoutes
  import OrangeBaseWeb.Routers.AuditRoutes
  import OrangeBaseWeb.Routers.NotificationRoutes
  import OrangeBaseWeb.Routers.AttachmentRoutes
  # import OrangeBaseWeb.Routers.AdminUserRoutes
  import OrangeBaseWeb.Routers.VehicleTrackerRoutes
  import OrangeBaseWeb.Routers.LanguageCoachRoutes
  import OrangeBaseWeb.Routers.TenantRoutes

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {OrangeBaseWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
    plug :fetch_current_scope_for_user
  end

  pipeline :api do
    plug :accepts, ["json"]
    plug OpenApiSpex.Plug.PutApiSpec, module: OrangeBaseWeb.ApiSpec
  end

  pipeline :api_auth do
    plug OrangeBaseWeb.Plugs.ApiAuth
  end

  pipeline :set_tenant do
    plug OrangeBaseWeb.Plugs.SetTenant
  end

  pipeline :people_read do
    plug OrangeBaseWeb.Plugs.RequirePermission, "people.read"
  end

  pipeline :housing_read do
    plug OrangeBaseWeb.Plugs.RequirePermission, "housing.read"
  end

  pipeline :finance_read do
    plug OrangeBaseWeb.Plugs.RequirePermission, "finance.read"
  end

  # Public APIs
  scope "/api", OrangeBaseWeb.API do
    pipe_through :api

    post "/login", SessionController, :create
    post "/refresh-token", SessionController, :refresh
  end

  scope "/api" do
    pipe_through :api

    get "/openapi", OpenApiSpex.Plug.RenderSpec, []
  end

  scope "/" do
    pipe_through :browser

    get "/swaggerui",
        OpenApiSpex.Plug.SwaggerUI,
        path: "/api/openapi",
        doc_expansion: "none",
        filter: true,
        deep_linking: true,
        default_models_expand_depth: -1,
        display_request_duration: true,
        persist_authorization: true,
        tags_sorter: "alpha",
        operations_sorter: "alpha"
  end

  # Protected APIs
  scope "/api", OrangeBaseWeb.API do
    pipe_through [:api, :api_auth, :set_tenant]

    get "/me", UserController, :me
    delete "/logout", SessionController, :logout
  end

  # People Module
  scope "/api/people", OrangeBaseWeb.API do
    pipe_through [:api, :api_auth, :set_tenant, :people_read]

    get "/", PeopleController, :index
    get "/:id", PeopleController, :show
  end

  # Housing Module
  scope "/api/housing", OrangeBaseWeb.API do
    pipe_through [:api, :api_auth, :set_tenant, :housing_read]

    get "/", HousingController, :index
  end

  # Finance Module
  scope "/api/finance", OrangeBaseWeb.API do
    pipe_through [:api, :api_auth, :set_tenant, :finance_read]

    get "/", FinanceController, :index
  end

  scope "/", OrangeBaseWeb do
    pipe_through :browser

    get "/", PageController, :home
  end

  notice_routes()
  user_routes()
  role_routes()
  permission_routes()
  module_routes()
  audit_routes()
  notification_routes()
  attachment_routes()
  vehicle_tracker_routes()
  language_coach_routes()
  tenant_routes()
  # admin_user_routes()

  if Application.compile_env(:orange_base, :dev_routes) do
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: OrangeBaseWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end

  scope "/", OrangeBaseWeb do
    pipe_through [:browser, :require_authenticated_user]

    live_session :require_authenticated_user,
      on_mount: [{OrangeBaseWeb.UserAuth, :require_authenticated}] do
      live "/users/settings", UserLive.Settings, :edit
      live "/users/settings/confirm-email/:token", UserLive.Settings, :confirm_email
    end

    post "/users/update-password", UserSessionController, :update_password
  end

  scope "/", OrangeBaseWeb do
    pipe_through [:browser]

    live_session :current_user,
      on_mount: [{OrangeBaseWeb.UserAuth, :mount_current_scope}] do
      live "/users/register", UserLive.Registration, :new
      live "/users/log-in", UserLive.Login, :new
      live "/users/log-in/:token", UserLive.Confirmation, :new
    end

    post "/users/log-in", UserSessionController, :create
    delete "/users/log-out", UserSessionController, :delete
  end
end
