defmodule OrangeBaseWeb.API.LanguageCoach.LearnerController do
  use OrangeBaseWeb, :controller
  alias OrangeBase.LanguageCoach
  alias OrangeBaseWeb.OpenApi.Operations.LanguageCoachLearnerOperation
  action_fallback OrangeBaseWeb.FallbackController
  def open_api_operation(action), do: LanguageCoachLearnerOperation.operation(action)
  def index(conn, _), do: render(conn, :index, learners: LanguageCoach.list_learners())

  def create(conn, %{"learner" => attrs}) do
    with {:ok, learner} <- LanguageCoach.create_learner(attrs, conn.assigns.current_user),
         do: conn |> put_status(:created) |> render(:show, learner: learner)
  end
end
