defmodule OrangeBase.Permissions do
  @moduledoc """
  Permission Management module. CRUD over `Accounts.Permission`.

  Permissions are referenced by code (e.g. "users.create") in route
  pipelines via `Plugs.RequirePermission`, so codes are immutable-by-convention
  and uniqueness is enforced.
  """

  import Ecto.Query, warn: false

  alias OrangeBase.Repo
  alias OrangeBase.Accounts.{Permission, RolePermission}
  alias OrangeBase.Core.{Pagination, Search}

  def list_permissions(params \\ %{}) do
    Permission
    |> maybe_filter_module(params["module"])
    |> Search.search(params["q"], [:name, :code, :module])
    |> order_by([p], asc: p.module, asc: p.code)
    |> Pagination.paginate(params)
  end

  def get_permission!(id), do: Repo.get!(Permission, id)

  def create_permission(attrs, current_user) do
    %Permission{}
    |> Permission.changeset(attrs, scope(current_user))
    |> Repo.insert()
  end

  def update_permission(%Permission{} = permission, attrs, current_user) do
    permission
    |> Permission.changeset(attrs, scope(current_user))
    |> Repo.update()
  end

  @doc "Hard-deletes a permission, refusing if it is still attached to any role."
  def delete_permission(%Permission{} = permission) do
    if in_use?(permission) do
      {:error, :permission_in_use}
    else
      Repo.delete(permission)
    end
  end

  def in_use?(%Permission{id: id}) do
    Repo.exists?(from rp in RolePermission, where: rp.permission_id == ^id)
  end

  defp maybe_filter_module(query, nil), do: query
  defp maybe_filter_module(query, ""), do: query
  defp maybe_filter_module(query, mod), do: where(query, [p], p.module == ^mod)

  defp scope(current_user), do: %{user: current_user}
end
