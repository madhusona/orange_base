defmodule OrangeBase.Workers.PurgeWorker do
  @moduledoc """
  Scheduled Oban worker that hard-deletes soft-deleted records whose
  `purge_after` has elapsed (30-day retention). Wire this to Oban.Plugins.Cron
  in config (see config_snippets/oban.exs).
  """

  use Oban.Worker, queue: :maintenance, max_attempts: 3

  import Ecto.Query

  alias OrangeBase.Repo
  alias OrangeBase.Core.SoftDelete
  alias OrangeBase.Notifications.Notification
  alias OrangeBase.Attachments

  @purgeable [Notification]

  @impl Oban.Worker
  def perform(%Oban.Job{}) do
    Enum.each(@purgeable, fn schema ->
      schema
      |> SoftDelete.purgeable()
      |> Repo.delete_all()
    end)

    # Attachments need their blobs removed too, so purge one-by-one.
    OrangeBase.Attachments.Attachment
    |> SoftDelete.purgeable()
    |> Repo.all()
    |> Enum.each(&Attachments.purge/1)

    :ok
  end
end
