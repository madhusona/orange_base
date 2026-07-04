defmodule OrangeBase.NoticesTest do
  use OrangeBase.DataCase

  alias OrangeBase.Notices
  alias OrangeBase.Notices.Notice

  import OrangeBase.AccountsFixtures

  @valid_attrs %{"title" => "General Notice", "description" => "This is a notice."}
  @update_attrs %{"title" => "Updated Notice", "description" => "Updated description."}
  @invalid_attrs %{"title" => nil, "description" => nil}

  setup do
    user = user_fixture()
    %{user: user}
  end

  test "create_notice/2 creates notice", %{user: user} do
    assert {:ok, %Notice{} = notice} = Notices.create_notice(@valid_attrs, user)
    assert notice.title == "General Notice"
    assert notice.created_by_id == user.id
  end

  test "create_notice/2 rejects invalid data", %{user: user} do
    assert {:error, %Ecto.Changeset{}} = Notices.create_notice(@invalid_attrs, user)
  end

  test "update_notice/3 updates notice", %{user: user} do
    {:ok, notice} = Notices.create_notice(@valid_attrs, user)
    assert {:ok, %Notice{} = notice} = Notices.update_notice(notice, @update_attrs, user)
    assert notice.title == "Updated Notice"
  end

  test "delete_notice/2 soft deletes for 30 days", %{user: user} do
    {:ok, notice} = Notices.create_notice(@valid_attrs, user)
    assert {:ok, deleted_notice} = Notices.delete_notice(notice, user)
    assert deleted_notice.deleted_at != nil
    assert deleted_notice.deleted_by_id == user.id
    assert DateTime.diff(deleted_notice.purge_after, deleted_notice.deleted_at, :day) == 30
    assert_raise Ecto.NoResultsError, fn -> Notices.get_notice!(notice.id) end
  end

  test "restore_notice/2 restores soft-deleted notice", %{user: user} do
    {:ok, notice} = Notices.create_notice(@valid_attrs, user)
    {:ok, deleted_notice} = Notices.delete_notice(notice, user)
    assert {:ok, restored_notice} = Notices.restore_notice(deleted_notice, user)
    assert restored_notice.deleted_at == nil
    assert restored_notice.purge_after == nil
    assert Notices.get_notice!(notice.id).id == notice.id
  end
end
