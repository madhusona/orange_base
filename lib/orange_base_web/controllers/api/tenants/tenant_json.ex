defmodule OrangeBaseWeb.API.Tenants.TenantJSON do
  alias OrangeBase.Tenants.Tenant

  def index(%{page: %{data: tenants, meta: meta}}) do
    %{data: Enum.map(tenants, &data/1), meta: meta}
  end

  def show(%{tenant: tenant}), do: %{data: data(tenant)}

  def data(%Tenant{} = tenant) do
    %{
      id: tenant.id,
      name: tenant.name,
      schema_name: tenant.schema_name,
      status: tenant.status,
      inserted_at: tenant.inserted_at,
      updated_at: tenant.updated_at
    }
  end
end
