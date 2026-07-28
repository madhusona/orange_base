defmodule OrangeBaseWeb.API.Notices.NoticeControllerTest do
  use OrangeBaseWeb.ConnCase

  alias OrangeBase.Repo
  alias OrangeBase.Accounts.{Guardian, Permission, Role, RolePermission, UserRole}
  alias OrangeBase.Modules.Module
  alias OrangeBase.Notices

  import OrangeBase.AccountsFixtures

  @create_attrs %{"title" => "API Notice", "description" => "Created from API"}
  @update_attrs %{"title" => "API Notice Updated", "description" => "Updated from API"}

  defp auth_conn(conn, user) do
    {:ok, token, _claims} = Guardian.encode_and_sign(user)
    put_req_header(conn, "authorization", "Bearer " <> token)
  end

  defp ensure_module_enabled do
    Repo.get_by(Module, code: "notices") ||
      Repo.insert!(%Module{name: "Notice Board", code: "notices", enabled: true})
  end

  defp grant(user, permission_codes) do
    ensure_module_enabled()

    role =
      Repo.insert!(%Role{
        name: "Test Role #{System.unique_integer()}",
        code: "test_role_#{System.unique_integer([:positive])}"
      })

    Repo.insert!(%UserRole{user_id: user.id, role_id: role.id})

    Enum.each(permission_codes, fn code ->
      permission =
        Repo.get_by(Permission, code: code) ||
          Repo.insert!(%Permission{name: code, code: code, module: "notices"})

      Repo.insert!(%RolePermission{role_id: role.id, permission_id: permission.id})
    end)

    user
  end

  setup %{conn: conn} do
    user = user_fixture()
    %{conn: put_req_header(conn, "accept", "application/json"), user: user}
  end

  test "viewer can list notices", %{conn: conn, user: user} do
    grant(user, ["notices.read"])
    {:ok, _notice} = Notices.create_notice(@create_attrs, user)

    conn =
      conn
      |> auth_conn(user)
      |> get(~p"/api/notices")

    assert %{"data" => [_]} = json_response(conn, 200)
  end

  test "viewer cannot create notice", %{conn: conn, user: user} do
    grant(user, ["notices.read"])

    conn =
      conn
      |> auth_conn(user)
      |> post(~p"/api/notices", notice: @create_attrs)

    assert json_response(conn, 403)["error"] == "Permission denied"
  end

  test "manager can create update delete and restore notice", %{conn: conn, user: user} do
    grant(user, [
      "notices.read",
      "notices.create",
      "notices.update",
      "notices.delete",
      "notices.restore"
    ])

    conn =
      conn
      |> auth_conn(user)
      |> post(~p"/api/notices", notice: @create_attrs)

    assert %{"data" => %{"id" => id}} = json_response(conn, 201)

    conn =
      build_conn()
      |> put_req_header("accept", "application/json")
      |> auth_conn(user)
      |> patch(~p"/api/notices/#{id}", notice: @update_attrs)

    assert json_response(conn, 200)["data"]["title"] == "API Notice Updated"

    conn =
      build_conn()
      |> put_req_header("accept", "application/json")
      |> auth_conn(user)
      |> delete(~p"/api/notices/#{id}")

    assert response(conn, 204)

    conn =
      build_conn()
      |> put_req_header("accept", "application/json")
      |> auth_conn(user)
      |> post(~p"/api/notices/#{id}/restore")

    assert json_response(conn, 200)["data"]["id"] == id
  end
end
