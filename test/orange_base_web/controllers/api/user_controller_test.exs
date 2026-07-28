defmodule OrangeBaseWeb.API.Users.UserControllerTest do
  @moduledoc """
  Integration test for the User Management API. Exercises the real
  pipeline: ApiAuth (Guardian) -> RequirePermission (RBAC) -> controller.

  Prerequisites: router macros wired (`user_routes()`) and migrations run.
  """
  use OrangeBaseWeb.ConnCase, async: true

  import OrangeBase.ManagementFixtures
  import OrangeBaseWeb.ApiAuthHelpers

  describe "authorization" do
    test "rejects an authenticated user without users.read", %{conn: conn} do
      user = user_with_permissions([])
      conn = conn |> authed_conn(user) |> get("/api/users")
      assert conn.status == 403
    end

    test "rejects an unauthenticated request", %{conn: conn} do
      conn = get(conn, "/api/users")
      assert conn.status == 401
    end
  end

  describe "index" do
    test "lists users for a permitted caller", %{conn: conn} do
      caller = user_with_permissions(["users.read"])
      _other = user_fixture()

      conn = conn |> authed_conn(caller) |> get("/api/users")
      body = json_response(conn, 200)

      assert is_list(body["data"])
      assert body["meta"]["page"] == 1
    end
  end

  describe "create / delete / restore" do
    test "creates, soft-deletes and restores a user", %{conn: conn} do
      caller =
        user_with_permissions(["users.create", "users.delete", "users.update", "users.read"])

      email = unique_email()

      conn1 =
        conn
        |> authed_conn(caller)
        |> post("/api/users", %{"user" => %{"email" => email, "name" => "Created"}})

      created = json_response(conn1, 201)["data"]
      assert created["email"] == email
      id = created["id"]

      del = conn |> authed_conn(caller) |> delete("/api/users/#{id}")
      assert del.status == 204

      # Now hidden from the active show endpoint.
      gone = conn |> authed_conn(caller) |> get("/api/users/#{id}")
      assert gone.status == 404

      restored =
        conn
        |> authed_conn(caller)
        |> post("/api/users/#{id}/restore")
        |> json_response(200)

      assert restored["data"]["id"] == id
    end

    test "returns 422 on invalid params", %{conn: conn} do
      caller = user_with_permissions(["users.create"])

      conn =
        conn
        |> authed_conn(caller)
        |> post("/api/users", %{"user" => %{"email" => "bad"}})

      assert json_response(conn, 422)["errors"]
    end
  end
end
