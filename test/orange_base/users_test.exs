defmodule OrangeBase.UsersTest do
  use OrangeBase.DataCase, async: true

  alias OrangeBase.Users
  alias OrangeBase.Accounts.User

  import OrangeBase.ManagementFixtures

  setup do
    %{actor: user_fixture()}
  end

  describe "create_user/2" do
    test "creates an active user and stamps the actor", %{actor: actor} do
      attrs = %{"email" => unique_email(), "name" => "Jane"}
      assert {:ok, %User{} = user} = Users.create_user(attrs, actor)
      assert user.name == "Jane"
      assert user.status == "active"
      assert user.created_by_id == actor.id
      assert user.updated_by_id == actor.id
    end

    test "requires a valid email", %{actor: actor} do
      assert {:error, changeset} = Users.create_user(%{"email" => "nope"}, actor)
      assert %{email: _} = errors_on(changeset)
    end

    test "rejects an invalid status", %{actor: actor} do
      attrs = %{"email" => unique_email(), "status" => "bogus"}
      assert {:error, changeset} = Users.create_user(attrs, actor)
      assert %{status: _} = errors_on(changeset)
    end
  end

  describe "soft delete + restore" do
    test "delete hides the user and sets retention; restore brings it back", %{actor: actor} do
      {:ok, user} = Users.create_user(%{"email" => unique_email()}, actor)

      assert {:ok, deleted} = Users.delete_user(user, actor)
      assert deleted.deleted_at
      assert deleted.purge_after

      assert_raise Ecto.NoResultsError, fn -> Users.get_user!(user.id) end
      assert Users.get_deleted_user!(user.id).id == user.id

      assert {:ok, restored} = Users.restore_user(deleted, actor)
      assert is_nil(restored.deleted_at)
      assert Users.get_user!(user.id).id == user.id
    end
  end

  describe "list_users/1" do
    test "paginates and excludes deleted users", %{actor: actor} do
      {:ok, keep} = Users.create_user(%{"email" => unique_email()}, actor)
      {:ok, gone} = Users.create_user(%{"email" => unique_email()}, actor)
      {:ok, _} = Users.delete_user(gone, actor)

      page = Users.list_users(%{"page_size" => 50})
      ids = Enum.map(page.data, & &1.id)

      assert keep.id in ids
      refute gone.id in ids
      assert page.meta.page == 1
    end

    test "search matches on email", %{actor: actor} do
      {:ok, user} = Users.create_user(%{"email" => "needle@example.com"}, actor)
      page = Users.list_users(%{"q" => "needle"})
      assert Enum.map(page.data, & &1.id) == [user.id]
    end
  end
end
