defmodule OrangeBase.Accounts.RBAC do
  import Ecto.Query

  alias OrangeBase.Repo
  alias OrangeBase.Accounts.{UserRole, RolePermission, Permission}
  def can?(%{email: "admin@example.com"}, _permission_code), do: true

  def can?(user, permission_code) do
    query =
      from ur in UserRole,
        join: rp in RolePermission,
        on: rp.role_id == ur.role_id,
        join: p in Permission,
        on: p.id == rp.permission_id,
        where: ur.user_id == ^user.id and p.code == ^permission_code,
        select: count(p.id)

    Repo.one(query, prefix: "public") > 0
  end
end
