defmodule OrangeBase.Notifications do
  @moduledoc """
  Notification Framework.

  Persists notifications and (for non-`in_app` channels) enqueues async
  delivery through Oban (`Workers.NotificationDeliveryWorker`). In-app
  notifications are considered delivered immediately.
  """

  import Ecto.Query, warn: false

  alias OrangeBase.Repo
  alias OrangeBase.Common.SoftDelete
  alias OrangeBase.Core.Pagination
  alias OrangeBase.Notifications.Notification
  alias OrangeBase.Workers.NotificationDeliveryWorker

  @doc """
  Creates a notification for a user and schedules delivery.

  `attrs` should include at least "user_id" and "title". `current_user`
  is the actor creating it (system actors may pass nil).
  """
  def notify(attrs, current_user \\ nil) do
    attrs = stamp_actor(attrs, current_user)

    with {:ok, notification} <- create_notification(attrs) do
      maybe_enqueue_delivery(notification)
      {:ok, notification}
    end
  end

  def create_notification(attrs) do
    %Notification{}
    |> Notification.changeset(attrs)
    |> Repo.insert(
      prefix: Repo.current_tenant()
    )
  end

  def list_for_user(user_id, params \\ %{}) do
    Notification
    |> SoftDelete.active()
    |> where([n], n.user_id == ^user_id)
    |> maybe_unread_only(params["unread"])
    |> order_by([n], desc: n.inserted_at)
    |> Pagination.paginate(params)
  end

  def unread_count(user_id) do
    Notification
    |> SoftDelete.active()
    |> where([n], n.user_id == ^user_id and is_nil(n.read_at))
    |> Repo.aggregate(:count, :id)
  end

  def get_for_user!(user_id, id) do
    Notification
    |> SoftDelete.active()
    |> where([n], n.user_id == ^user_id)
    |> Repo.get!(id)
  end

  def mark_read(%Notification{} = notification) do
    notification
    |> Notification.changeset(%{read_at: DateTime.utc_now() |> DateTime.truncate(:second)})
    |> Repo.update(
      prefix: Repo.current_tenant()
    )
  end

  def mark_all_read(user_id) do
    now = DateTime.utc_now() |> DateTime.truncate(:second)

    {count, _} =
      Repo.update_all(
        from(n in Notification,
          where: n.user_id == ^user_id and is_nil(n.read_at) and is_nil(n.deleted_at)
        ),
        set: [read_at: now, updated_at: now]
      )

    {:ok, count}
  end

  def mark_delivered(%Notification{} = notification) do
    notification
    |> Notification.changeset(%{
      status: "delivered",
      delivered_at: DateTime.utc_now() |> DateTime.truncate(:second)
    })
    |> Repo.update(
      prefix: Repo.current_tenant()
    )
  end

  def delete_notification(%Notification{} = notification, current_user) do
    notification
    |> SoftDelete.soft_delete_changeset(current_user)
    |> Repo.update(
      prefix: Repo.current_tenant()
    )
  end

  defp maybe_unread_only(query, truthy) when truthy in [true, "true", "1"] do
    where(query, [n], is_nil(n.read_at))
  end

  defp maybe_unread_only(query, _), do: query

  defp maybe_enqueue_delivery(%Notification{channel: "in_app"} = n) do
    # in-app: nothing external to do; mark delivered synchronously
    mark_delivered(n)
  end

  defp maybe_enqueue_delivery(%Notification{id: id}) do
    %{notification_id: id}
    |> NotificationDeliveryWorker.new()
    |> Oban.insert()
  end

  defp stamp_actor(attrs, nil), do: attrs

  defp stamp_actor(attrs, %{id: id}) do
    attrs
    |> Map.put("created_by_id", id)
    |> Map.put("updated_by_id", id)
  end
end
