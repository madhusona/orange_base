defmodule OrangeBase.LanguageCoach.Workers.ProcessTurnWorker do
  use Oban.Worker, queue: :language_coach, max_attempts: 3

  alias OrangeBase.{LanguageCoach, Repo}
  alias OrangeBase.LanguageCoach.{Processor, Turn}

  @impl Oban.Worker
  def perform(%Oban.Job{
        args: %{
          "tenant_schema" => schema,
          "turn_id" => turn_id
        }
      }) do
    previous = Repo.current_tenant()
    Repo.put_tenant(schema)

    try do
      turn = Repo.get!(Turn, turn_id, prefix: schema)

      {:ok, turn} =
        turn
        |> Turn.changeset(%{
          processing_status: "processing",
          processing_error: nil
        })
        |> Repo.update(prefix: schema)

      # Load tenant settings when the job runs, so queued work uses the
      # tenant's current provider/model configuration.
      settings = LanguageCoach.current_settings!()

      case Processor.process(turn, settings) do
        {:ok, _turn} ->
          :ok

        {:error, reason} ->
          turn
          |> Turn.changeset(%{
            processing_status: "failed",
            processing_error: inspect(reason)
          })
          |> Repo.update(prefix: schema)

          {:error, reason}
      end
    after
      Repo.put_tenant(previous)
    end
  end
end
