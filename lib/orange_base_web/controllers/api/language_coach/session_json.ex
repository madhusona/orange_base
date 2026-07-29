defmodule OrangeBaseWeb.API.LanguageCoach.SessionJSON do
  def programmes(%{programmes: ps}),
    do: %{
      data:
        Enum.map(
          ps,
          &Map.take(&1, [:id, :code, :name, :description, :difficulty_level, :settings])
        )
    }

  def show(%{session: s}),
    do: %{
      data:
        Map.take(s, [
          :id,
          :learner_id,
          :programme_id,
          :status,
          :started_at,
          :completed_at,
          :total_turns,
          :overall_score,
          :metadata,
          :inserted_at
        ])
    }
end
