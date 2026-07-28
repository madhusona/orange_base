defmodule OrangeBase.PermissionsTest do
  use OrangeBase.DataCase, async: true

  alias OrangeBase.{Permissions, Roles}
  alias OrangeBase.Accounts.Permission

  import OrangeBase.ManagementFixtures

  setup do
    %{actor: user_fixture()}
  end

  test "create + uniqueness on code", %{actor: actor} do
    attrs = %{"code" => "things.read", "name" => "Read things", "module" => "things"}
    assert {:ok, %Permission{}} = Permissions.create_permission(attrs, actor)
    assert {:error, changeset} = Permissions.create_permission(attrs, actor)
    assert %{code: _} = errors_on(changeset)
  end

  test "delete refuses when attached to a role", %{actor: actor} do
    perm = permission_fixture()
    role = role_fixture()
    {:ok, _} = Roles.set_role_permissions(role, [perm.id], actor)

    assert {:error, :permission_in_use} = Permissions.delete_permission(perm)
  end

  test "delete succeeds when unused" do
    perm = permission_fixture()
    assert {:ok, _} = Permissions.delete_permission(perm)
  end

  test "list filters by module", %{actor: actor} do
    {:ok, p} =
      Permissions.create_permission(
        %{"code" => "billing.read", "name" => "x", "module" => "billing"},
        actor
      )

    _other = permission_fixture(%{module: "other"})

    page = Permissions.list_permissions(%{"module" => "billing"})
    assert Enum.map(page.data, & &1.id) == [p.id]
  end
end
