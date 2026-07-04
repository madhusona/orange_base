defmodule OrangeBase.Workers.NotificationDeliveryWorker do
  @moduledoc """
  Oban worker that delivers a notification over its external channel
  (email/sms). In-app notifications never reach here. On success it marks
  the notification delivered; failures bubble up so Oban retries with backoff.
  """

  use Oban.Worker, queue: :notifications, max_attempts: 5

  alias OrangeBase.Repo
  alias OrangeBase.Notifications
  alias OrangeBase.Notifications.Notification

  @impl Oban.Worker
  def perform(%Oban.Job{args: %{"notification_id" => id}}) do
    case Repo.get(Notification, id) do
      nil ->
        # Notification was deleted before delivery; nothing to do.
        :ok

      %Notification{} = notification ->
        with :ok <- deliver(notification),
             {:ok, _} <- Notifications.mark_delivered(notification) do
          :ok
        end
    end
  end

  # Replace these stubs with real adapters (Swoosh mailer, SMS gateway, ...).
  defp deliver(%Notification{channel: "email"} = n) do
    require Logger
    Logger.info("[notify] email -> user #{n.user_id}: #{n.title}")
    :ok
  end

  defp deliver(%Notification{channel: "sms"} = n) do
    require Logger
    Logger.info("[notify] sms -> user #{n.user_id}: #{n.title}")
    :ok
  end

  defp deliver(%Notification{channel: other}), do: {:error, {:unsupported_channel, other}}
end
