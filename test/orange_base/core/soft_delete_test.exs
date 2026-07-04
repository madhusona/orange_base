defmodule OrangeBase.Core.SoftDeleteTest do
  use ExUnit.Case, async: true

  alias OrangeBase.Core.SoftDelete

  test "soft_delete_attrs marks record for 30 day retention" do
    attrs = SoftDelete.soft_delete_attrs(10)

    assert attrs.deleted_by_id == 10
    assert %DateTime{} = attrs.deleted_at
    assert %DateTime{} = attrs.purge_after
    assert DateTime.diff(attrs.purge_after, attrs.deleted_at, :day) == 30
  end

  test "restore_attrs clears delete tracking fields" do
    assert SoftDelete.restore_attrs() == %{deleted_at: nil, deleted_by_id: nil, purge_after: nil}
  end
end
