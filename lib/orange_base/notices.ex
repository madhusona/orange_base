defmodule OrangeBase.Notices do
  @moduledoc """
  Notice Board module.
  Fields: title, description.
  Soft delete: records are kept for 30 days and can be restored.
  """

  import Ecto.Query, warn: false

  alias OrangeBase.Repo
  alias OrangeBase.Common.SoftDelete
  alias OrangeBase.Notices.Notice

  def list_notices do
    Notice
    |> SoftDelete.active()
    |> order_by([n], desc: n.inserted_at)
    |> Repo.all()
  end

  def list_deleted_notices do
    Notice
    |> SoftDelete.deleted()
    |> order_by([n], desc: n.deleted_at)
    |> Repo.all()
  end

  def get_notice!(id) do
    Notice
    |> SoftDelete.active()
    |> Repo.get!(id)
  end

  def get_deleted_notice!(id) do
    Notice
    |> SoftDelete.deleted()
    |> Repo.get!(id)
  end

  def create_notice(attrs \\ %{}, current_user) do
    attrs =
      attrs
      |> Map.put("created_by_id", current_user.id)
      |> Map.put("updated_by_id", current_user.id)

    %Notice{}
    |> Notice.changeset(attrs)
    |> Repo.insert(
      prefix: Repo.current_tenant()
    )
  end

  def update_notice(%Notice{} = notice, attrs, current_user) do
    attrs = Map.put(attrs, "updated_by_id", current_user.id)

    notice
    |> Notice.changeset(attrs)
    |> Repo.update(
      prefix: Repo.current_tenant()
    )
  end

  def delete_notice(%Notice{} = notice, current_user) do
    notice
    |> SoftDelete.soft_delete_changeset(current_user)
    |> Repo.update(
      prefix: Repo.current_tenant()
    )
  end

  def restore_notice(%Notice{} = notice, current_user) do
    notice
    |> SoftDelete.restore_changeset()
    |> Ecto.Changeset.put_change(:updated_by_id, current_user.id)
    |> Repo.update(
      prefix: Repo.current_tenant()
    )
  end

  def change_notice(%Notice{} = notice, attrs \\ %{}) do
    Notice.changeset(notice, attrs)
  end
end
