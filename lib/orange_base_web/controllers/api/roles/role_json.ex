defmodule OrangeBaseWeb.API.Roles.RoleJSON do
  alias OrangeBase.Accounts.{Role, Permission}

  def index(%{page: %{data: roles, meta: meta}}) do
    %{data: Enum.map(roles, &data/1), meta: meta}
  end

  def show(%{role: role, permissions: permissions}) do
    %{data: Map.put(data(role), :permissions, Enum.map(permissions, &permission/1))}
  end

  def data(%Role{} = r) do
    %{id: r.id, name: r.name, code: r.code,
      inserted_at: r.inserted_at, updated_at: r.updated_at}
  end

  defp permission(%Permission{} = p) do
    %{id: p.id, name: p.name, code: p.code, module: p.module}
  end
end
