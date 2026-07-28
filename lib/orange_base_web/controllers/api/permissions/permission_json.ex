defmodule OrangeBaseWeb.API.Permissions.PermissionJSON do
  alias OrangeBase.Accounts.Permission

  def index(%{page: %{data: permissions, meta: meta}}) do
    %{data: Enum.map(permissions, &data/1), meta: meta}
  end

  def show(%{permission: permission}), do: %{data: data(permission)}

  def data(%Permission{} = p) do
    %{
      id: p.id,
      name: p.name,
      code: p.code,
      module: p.module,
      inserted_at: p.inserted_at,
      updated_at: p.updated_at
    }
  end
end
