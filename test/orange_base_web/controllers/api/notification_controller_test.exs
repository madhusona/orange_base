defmodule OrangeBaseWeb.API.Notifications.NotificationControllerTest do
  @moduledoc """
  Integration test for the self-service Notification API.
  Prerequisites: router macros wired (`notification_routes()`) and migrations run.
  """
  use OrangeBaseWeb.ConnCase, async: true

  import OrangeBase.ManagementFixtures
  import OrangeBaseWeb.ApiAuthHelpers

  test "a user sees only their own notifications with an unread count", %{conn: conn} do
    user = user_fixture()
    other = user_fixture()
    mine = notification_fixture(user)
    _theirs = notification_fixture(other)

    body =
      conn
      |> authed_conn(user)
      |> get("/api/notifications")
      |> json_response(200)

    assert Enum.map(body["data"], & &1["id"]) == [mine.id]
    assert body["meta"]["unread_count"] == 1
  end

  test "marking read drops the unread count", %{conn: conn} do
    user = user_fixture()
    n = notification_fixture(user)

    read = conn |> authed_conn(user) |> post("/api/notifications/#{n.id}/read")
    assert json_response(read, 200)["data"]["read_at"]

    body = conn |> authed_conn(user) |> get("/api/notifications") |> json_response(200)
    assert body["meta"]["unread_count"] == 0
  end

  test "a user cannot read another user's notification", %{conn: conn} do
    user = user_fixture()
    other = user_fixture()
    n = notification_fixture(other)

    conn = conn |> authed_conn(user) |> get("/api/notifications/#{n.id}")
    assert conn.status == 404
  end
end
