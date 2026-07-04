defmodule OrangeBase.Users do
  @moduledoc """
  User Management module.

  Admin-facing CRUD over `Accounts.User`, with soft delete + restore
  (30-day retention via `Common.SoftDelete`), pagination and search.
  Self-registration / auth still lives in `OrangeBase.Accounts`.
  """

  import Ecto.Query, warn: false

  alias OrangeBase.Repo
  alias OrangeBase.Accounts.User
  alias OrangeBase.Common.SoftDelete
  alias OrangeBase.Core.{Pagination, Search}

  @search_fields [:email, :name]

  @doc """
  Plain list of all active (non-deleted) users, newest first.

  Used by the admin LiveView and any caller that wants a bare list.
  For the paginated + searchable API shape, use `list_users/1`.
  """
  def list_users do
    User
    |> SoftDelete.active()
    |> order_by([u], desc: u.inserted_at)
    |> Repo.all()
  end

  @doc """
  Paginated + searchable list of active (non-deleted) users.

  Returns `%{data: [...], meta: %{...}}` per `Core.Pagination`.
  Reads `params["q"]` (search), `params["page"]`, `params["page_size"]`.
  """
  def list_users(params) do
    User
    |> SoftDelete.active()
    |> Search.search(params["q"], @search_fields)
    |> order_by([u], desc: u.inserted_at)
    |> Pagination.paginate(params)
  end

  @doc "Paginated list of soft-deleted users (restore candidates)."
  def list_deleted_users(params \\ %{}) do
    User
    |> SoftDelete.deleted()
    |> order_by([u], desc: u.deleted_at)
    |> Pagination.paginate(params)
  end

  def get_user!(id) do
    User
    |> SoftDelete.active()
    |> Repo.get!(id)
  end

  def get_deleted_user!(id) do
    User
    |> SoftDelete.deleted()
    |> Repo.get!(id)
  end

  def create_user(attrs, current_user) do
    attrs =
      attrs
      |> put_actor("created_by_id", current_user)
      |> put_actor("updated_by_id", current_user)

    %User{}
    |> User.management_changeset(attrs)
    |> Repo.insert()
  end

  def update_user(%User{} = user, attrs, current_user) do
    attrs = put_actor(attrs, "updated_by_id", current_user)

    user
    |> User.management_changeset(attrs)
    |> Repo.update()
  end

  def delete_user(%User{} = user, current_user) do
    user
    |> SoftDelete.soft_delete_changeset(current_user)
    |> Repo.update()
  end

  def restore_user(%User{} = user, current_user) do
    user
    |> SoftDelete.restore_changeset()
    |> Ecto.Changeset.put_change(:updated_by_id, current_user.id)
    |> Repo.update()
  end

  def change_user(%User{} = user, attrs \\ %{}) do
    User.management_changeset(user, attrs)
  end

  defp put_actor(attrs, key, %{id: id}), do: Map.put(attrs, key, id)
  defp put_actor(attrs, _key, _), do: attrs
end
