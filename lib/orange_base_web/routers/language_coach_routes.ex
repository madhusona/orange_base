defmodule OrangeBaseWeb.Routers.LanguageCoachRoutes do
  defmacro language_coach_routes do
    quote do
      pipeline :language_coach_enabled do
        plug OrangeBaseWeb.Plugs.ModuleEnabled, "language_coach"
      end

      pipeline :language_coach_practice do
        plug OrangeBaseWeb.Plugs.RequirePermission, "language_coach.practice"
      end

      pipeline :language_coach_admin do
        plug OrangeBaseWeb.Plugs.RequirePermission, "language_coach.manage_settings"
      end

      pipeline :language_coach_manage_learners do
        plug OrangeBaseWeb.Plugs.RequirePermission, "language_coach.manage_learners"
      end

      scope "/api/language-coach", OrangeBaseWeb.API.LanguageCoach do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :language_coach_enabled,
          :language_coach_practice
        ]

        get "/programmes", SessionController, :programmes
        post "/sessions", SessionController, :create
        get "/sessions/:id", SessionController, :show
        post "/sessions/:session_id/turns", TurnController, :create
        get "/turns/:id", TurnController, :show
      end

      scope "/api/language-coach", OrangeBaseWeb.API.LanguageCoach do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :language_coach_enabled,
          :language_coach_manage_learners
        ]

        get "/learners", LearnerController, :index
        post "/learners", LearnerController, :create
      end

      scope "/api/language-coach", OrangeBaseWeb.API.LanguageCoach do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :language_coach_enabled,
          :language_coach_admin
        ]

        get "/settings", SettingsController, :show
        put "/settings", SettingsController, :update
        patch "/settings", SettingsController, :update
      end
    end
  end
end
