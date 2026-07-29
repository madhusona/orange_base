defmodule OrangeBaseWeb.API.LanguageCoach.SettingsController do
  use OrangeBaseWeb, :controller
  alias OrangeBase.LanguageCoach
  alias OrangeBaseWeb.OpenApi.Operations.LanguageCoachSettingsOperation
  action_fallback OrangeBaseWeb.FallbackController
  def open_api_operation(action), do: LanguageCoachSettingsOperation.operation(action)

  def show(conn, _params) do
    {:ok, settings} = LanguageCoach.get_or_create_settings(conn.assigns.current_user)
    render(conn, :show, settings: settings)
  end

  def update(conn, %{"settings" => attrs}) do
    {:ok, settings} = LanguageCoach.get_or_create_settings(conn.assigns.current_user)

    with {:ok, updated} <-
           LanguageCoach.update_settings(settings, attrs, conn.assigns.current_user),
         do: render(conn, :show, settings: updated)
  end
end
