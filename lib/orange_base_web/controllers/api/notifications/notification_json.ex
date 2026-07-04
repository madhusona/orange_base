defmodule OrangeBaseWeb.API.Notifications.NotificationJSON do
  alias OrangeBase.Notifications.Notification

  def index(%{page: %{data: notifications, meta: meta}, unread_count: unread}) do
    %{
      data: Enum.map(notifications, &data/1),
      meta: Map.put(meta, :unread_count, unread)
    }
  end

  def show(%{notification: notification}), do: %{data: data(notification)}

  def data(%Notification{} = n) do
    %{
      id: n.id,
      user_id: n.user_id,
      title: n.title,
      body: n.body,
      type: n.type,
      channel: n.channel,
      metadata: n.metadata,
      status: n.status,
      read_at: n.read_at,
      delivered_at: n.delivered_at,
      inserted_at: n.inserted_at
    }
  end
end
