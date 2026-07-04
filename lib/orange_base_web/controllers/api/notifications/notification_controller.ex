defmodule OrangeBaseWeb.API.Notifications.NotificationController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.Notifications

  action_fallback OrangeBaseWeb.FallbackController

  def index(conn, params) do
    user = conn.assigns.current_user
    page = Notifications.list_for_user(user.id, params)
    render(conn, :index, page: page, unread_count: Notifications.unread_count(user.id))
  end

  def show(conn, %{"id" => id}) do
    user = conn.assigns.current_user
    render(conn, :show, notification: Notifications.get_for_user!(user.id, id))
  end

  def mark_read(conn, %{"id" => id}) do
    user = conn.assigns.current_user
    notification = Notifications.get_for_user!(user.id, id)

    with {:ok, notification} <- Notifications.mark_read(notification) do
      render(conn, :show, notification: notification)
    end
  end

  def mark_all_read(conn, _params) do
    user = conn.assigns.current_user
    {:ok, count} = Notifications.mark_all_read(user.id)
    json(conn, %{data: %{marked_read: count}})
  end

  def delete(conn, %{"id" => id}) do
    user = conn.assigns.current_user
    notification = Notifications.get_for_user!(user.id, id)

    with {:ok, _} <- Notifications.delete_notification(notification, user) do
      send_resp(conn, :no_content, "")
    end
  end
end
