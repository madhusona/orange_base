defmodule OrangeBase.Roles do
  @moduledoc """
  Role Management module.

  CRUD over `Accounts.Role`, plus assignment helpers:
    * role <-> permission   (via RolePermission)
    * user <-> role         (via UserRole)
  """

  import Ecto.Query, warn: false

  alias OrangeBase.Repo
  alias OrangeBase.Accounts.{Role, Permission, RolePermission, UserRole}
  alias OrangeBase.Core.{Pagination, Search}

  ## --- Role CRUD ---

  def list_roles(params \\ %{}) do
    Role
    |> Search.search(params["q"], [:name, :code])
    |> order_by([r], asc: r.name)
    |> Pagination.paginate(params)
  end

  def get_role!(id), do: Repo.get!(Role, id)

  def create_role(attrs, current_user) do
    %Role{}
    |> Role.changeset(attrs, scope(current_user))
    |> Repo.insert()
  end

  def update_role(%Role{} = role, attrs, current_user) do
    role
    |> Role.changeset(attrs, scope(current_user))
    |> Repo.update()
  end

  def delete_role(%Role{} = role) do
    if role_assigned?(role) do
      {:error, :role_in_use}
    else
      Repo.transaction(fn ->
        Repo.delete_all(from rp in RolePermission, where: rp.role_id == ^role.id)
        Repo.delete!(role)
      end)
      |> case do
        {:ok, deleted} -> {:ok, deleted}
        other -> other
      end
    end
  end

  def role_assigned?(%Role{id: id}) do
    Repo.exists?(from ur in UserRole, where: ur.role_id == ^id)
  end

  ## --- Permissions on a role ---

  @doc "Returns the permissions currently granted to a role."
  def list_role_permissions(%Role{id: role_id}) do
    Repo.all(
      from p in Permission,
        join: rp in RolePermission,
        on: rp.permission_id == p.id,
        where: rp.role_id == ^role_id,
        order_by: [asc: p.module, asc: p.code]
    )
  end

  @doc """
  Replaces the full set of permissions on a role with `permission_ids`.
  Idempotent: existing links are cleared, then the given ones inserted.
  """
  def set_role_permissions(%Role{} = role, permission_ids, current_user)
      when is_list(permission_ids) do
    now = DateTime.utc_now() |> DateTime.truncate(:second)

    rows =
      Enum.map(permission_ids, fn pid ->
        %{
          role_id: role.id,
          permission_id: pid,
          user_id: current_user.id,
          inserted_at: now,
          updated_at: now
        }
      end)

    Repo.transaction(fn ->
      Repo.delete_all(from rp in RolePermission, where: rp.role_id == ^role.id)
      if rows != [], do: Repo.insert_all(RolePermission, rows)
      list_role_permissions(role)
    end)
  end

  ## --- Roles on a user ---

  def assign_role_to_user(user_id, role_id) do
    %UserRole{}
    |> UserRole.changeset(%{
      user_id: user_id,
      role_id: role_id
    })
    |> Repo.insert(on_conflict: :nothing)
  end

  def remove_role_from_user(user_id, role_id) do
    with {user_id, ""} <- Integer.parse(to_string(user_id)),
         {role_id, ""} <- Integer.parse(to_string(role_id)) do
      {count, _} =
        Repo.delete_all(
          from ur in UserRole,
            where: ur.user_id == ^user_id and ur.role_id == ^role_id
        )

      {:ok, count}
    else
      _ -> {:error, :invalid_id}
    end
  end

  def list_user_roles(user_id) do
    Repo.all(
      from r in Role,
        join: ur in UserRole,
        on: ur.role_id == r.id,
        where: ur.user_id == ^user_id,
        order_by: [asc: r.name]
    )
  end

  defp scope(current_user), do: %{user: current_user}
end
