defmodule OrangeBaseWeb.API.LanguageCoach.TurnController do
  use OrangeBaseWeb, :controller
  alias OrangeBase.LanguageCoach
  alias OrangeBaseWeb.OpenApi.Operations.LanguageCoachTurnOperation
  action_fallback OrangeBaseWeb.FallbackController
  def open_api_operation(action), do: LanguageCoachTurnOperation.operation(action)

  def create(conn, %{"session_id" => session_id, "audio" => %Plug.Upload{} = upload} = params) do
    session = LanguageCoach.get_session!(session_id)

    with {:ok, turn} <-
           LanguageCoach.create_turn(session, upload, params, conn.assigns.current_user) do
      conn |> put_status(:accepted) |> render(:show, turn: turn)
    end
  end

  def show(conn, %{"id" => id}), do: render(conn, :show, turn: LanguageCoach.get_turn!(id))
end
