defmodule OrangeBaseWeb.API.LanguageCoach.LearnerJSON do
  def index(%{learners: learners}), do: %{data: Enum.map(learners, &data/1)}
  def show(%{learner: learner}), do: %{data: data(learner)}

  defp data(l),
    do:
      Map.take(l, [
        :id,
        :user_id,
        :display_name,
        :age_group,
        :native_language,
        :english_level,
        :preferred_voice,
        :status,
        :settings,
        :inserted_at,
        :updated_at
      ])
end
