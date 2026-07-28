defmodule OrangeBase.RolesTest do
  use OrangeBase.DataCase, async: true

  alias OrangeBase.Roles
  alias OrangeBase.Accounts.Role

  import OrangeBase.ManagementFixtures

  setup do
    %{actor: user_fixture()}
  end

  test "create role", %{actor: actor} do
    assert {:ok, %Role{} = role} =
             Roles.create_role(%{"name" => "Editor", "code" => "editor"}, actor)

    assert role.code == "editor"
  end

  test "set_role_permissions replaces the full set", %{actor: actor} do
    role = role_fixture()
    p1 = permission_fixture()
    p2 = permission_fixture()
    p3 = permission_fixture()

    {:ok, perms} = Roles.set_role_permissions(role, [p1.id, p2.id], actor)
    assert Enum.map(perms, & &1.id) |> Enum.sort() == Enum.sort([p1.id, p2.id])

    {:ok, perms2} = Roles.set_role_permissions(role, [p3.id], actor)
    assert Enum.map(perms2, & &1.id) == [p3.id]
  end

  test "assign + remove role on a user", %{actor: _actor} do
    user = user_fixture()
    role = role_fixture()

    assert {:ok, _} = Roles.assign_role_to_user(user.id, role.id)
    assert Enum.map(Roles.list_user_roles(user.id), & &1.id) == [role.id]

    # idempotent
    assert {:ok, _} = Roles.assign_role_to_user(user.id, role.id)
    assert length(Roles.list_user_roles(user.id)) == 1

    assert {:ok, 1} = Roles.remove_role_from_user(user.id, role.id)
    assert Roles.list_user_roles(user.id) == []
  end

  test "delete refuses when role assigned to a user", %{actor: _actor} do
    user = user_fixture()
    role = role_fixture()
    {:ok, _} = Roles.assign_role_to_user(user.id, role.id)

    assert {:error, :role_in_use} = Roles.delete_role(role)
  end
end
