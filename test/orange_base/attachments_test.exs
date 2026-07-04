defmodule OrangeBase.AttachmentsTest do
  use OrangeBase.DataCase, async: true

  alias OrangeBase.Attachments
  alias OrangeBase.Attachments.Attachment

  import OrangeBase.ManagementFixtures

  setup do
    %{user: user_fixture()}
  end

  test "attach stores bytes + metadata, scoped to a polymorphic owner", %{user: user} do
    upload = %{binary: "hello world", filename: "note.txt", content_type: "text/plain"}

    assert {:ok, %Attachment{} = a} = Attachments.attach("notice", 42, upload, user)
    assert a.owner_type == "notice"
    assert a.owner_id == 42
    assert a.byte_size == byte_size("hello world")
    assert a.checksum
    assert a.created_by_id == user.id

    assert {:ok, "hello world"} = Attachments.download(a)
    assert Enum.map(Attachments.list_for("notice", 42), & &1.id) == [a.id]
  end

  test "rejects empty files", %{user: user} do
    upload = %{binary: "", filename: "empty.txt", content_type: "text/plain"}
    assert {:error, changeset} = Attachments.attach("notice", 1, upload, user)
    assert %{byte_size: _} = errors_on(changeset)
  end

  test "soft delete hides it from listings", %{user: user} do
    upload = %{binary: "data", filename: "f.bin", content_type: nil}
    {:ok, a} = Attachments.attach("quiz", 7, upload, user)

    {:ok, _} = Attachments.delete_attachment(a, user)
    assert Attachments.list_for("quiz", 7) == []
  end

  test "purge removes blob and row", %{user: user} do
    upload = %{binary: "bye", filename: "f.bin", content_type: nil}
    {:ok, a} = Attachments.attach("quiz", 9, upload, user)

    assert {:ok, _} = Attachments.purge(a)
    assert {:error, :enoent} = Attachments.download(a)
  end
end
