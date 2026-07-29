defmodule OrangeBaseWeb.API.LanguageCoach.SessionController do
  use OrangeBaseWeb, :controller
  alias OrangeBase.LanguageCoach
  alias OrangeBaseWeb.OpenApi.Operations.LanguageCoachSessionOperation
  action_fallback OrangeBaseWeb.FallbackController
  def open_api_operation(action), do: LanguageCoachSessionOperation.operation(action)

  def programmes(conn, _),
    do: render(conn, :programmes, programmes: LanguageCoach.list_programmes())

  def create(conn, %{"session" => attrs}) do
    with {:ok, session} <- LanguageCoach.create_session(attrs, conn.assigns.current_user),
         do: conn |> put_status(:created) |> render(:show, session: session)
  end

  def show(conn, %{"id" => id}), do: render(conn, :show, session: LanguageCoach.get_session!(id))
end
