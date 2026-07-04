defmodule OrangeBase.NotificationsTest do
  use OrangeBase.DataCase, async: true

  alias OrangeBase.Notifications

  import OrangeBase.ManagementFixtures

  setup do
    %{user: user_fixture()}
  end

  test "notify/2 with in_app channel marks delivered immediately", %{user: user} do
    assert {:ok, n} =
             Notifications.notify(%{
               "user_id" => user.id,
               "title" => "Welcome",
               "type" => "info",
               "channel" => "in_app"
             })

    assert n.status == "delivered"
    assert n.delivered_at
  end

  test "notify/2 with email channel enqueues an Oban job", %{user: user} do
    assert {:ok, n} =
             Notifications.notify(%{
               "user_id" => user.id,
               "title" => "Reset",
               "type" => "info",
               "channel" => "email"
             })

    # With `config :orange_base, Oban, testing: :inline` the worker runs
    # synchronously, so the notification ends up delivered.
    reloaded = Notifications.get_for_user!(user.id, n.id)
    assert reloaded.status == "delivered"
  end

  test "unread_count and mark_read / mark_all_read", %{user: user} do
    n1 = notification_fixture(user)
    _n2 = notification_fixture(user)
    assert Notifications.unread_count(user.id) == 2

    {:ok, _} = Notifications.mark_read(n1)
    assert Notifications.unread_count(user.id) == 1

    {:ok, 1} = Notifications.mark_all_read(user.id)
    assert Notifications.unread_count(user.id) == 0
  end

  test "list_for_user scopes to the user and supports unread filter", %{user: user} do
    other = user_fixture()
    mine = notification_fixture(user)
    _theirs = notification_fixture(other)

    page = Notifications.list_for_user(user.id, %{})
    assert Enum.map(page.data, & &1.id) == [mine.id]

    {:ok, _} = Notifications.mark_read(mine)
    unread = Notifications.list_for_user(user.id, %{"unread" => "true"})
    assert unread.data == []
  end

  test "soft delete hides notification", %{user: user} do
    n = notification_fixture(user)
    {:ok, _} = Notifications.delete_notification(n, user)
    assert_raise Ecto.NoResultsError, fn -> Notifications.get_for_user!(user.id, n.id) end
  end
end
