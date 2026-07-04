defmodule OrangeBase.Common.SoftDelete do
  @moduledoc """
  Common soft-delete helper for all modules.
  A deleted record is retained for 30 days and can be restored before purge.
  """

  import Ecto.Query
  import Ecto.Changeset

  @retention_days 30

  def retention_days, do: @retention_days

  def active(queryable) do
    from q in queryable, where: is_nil(field(q, :deleted_at))
  end

  def deleted(queryable) do
    from q in queryable, where: not is_nil(field(q, :deleted_at))
  end

  def soft_delete_changeset(schema, current_user) do
    now = DateTime.utc_now(:second)

    schema
    |> change(%{
      deleted_at: now,
      deleted_by_id: current_user.id,
      purge_after: DateTime.add(now, @retention_days, :day)
    })
  end

  def restore_changeset(schema) do
    schema
    |> change(%{
      deleted_at: nil,
      deleted_by_id: nil,
      purge_after: nil
    })
  end
end
