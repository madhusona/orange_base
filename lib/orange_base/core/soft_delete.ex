defmodule OrangeBase.Core.SoftDelete do
  @moduledoc "Common soft-delete helpers. Each soft-deletable schema must have deleted_at, deleted_by_id and purge_after."

  import Ecto.Query

  def soft_delete_attrs(user_id) do
    now = DateTime.utc_now() |> DateTime.truncate(:second)

    %{
      deleted_at: now,
      deleted_by_id: user_id,
      purge_after: DateTime.add(now, 30, :day)
    }
  end

  def restore_attrs do
    %{
      deleted_at: nil,
      deleted_by_id: nil,
      purge_after: nil
    }
  end

  def active(queryable) do
    from q in queryable, where: is_nil(q.deleted_at)
  end

  def deleted(queryable) do
    from q in queryable, where: not is_nil(q.deleted_at)
  end

  def purgeable(queryable) do
    now = DateTime.utc_now() |> DateTime.truncate(:second)
    from q in queryable, where: not is_nil(q.purge_after) and q.purge_after <= ^now
  end
end
