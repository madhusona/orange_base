defmodule OrangeBase.Modules.TenantModule do
  use Ecto.Schema
  import Ecto.Changeset

  schema "tenant_modules" do
    field :enabled, :boolean, default: false

    belongs_to :tenant, OrangeBase.Tenants.Tenant
    belongs_to :module, OrangeBase.Modules.Module
    belongs_to :user, OrangeBase.Accounts.User

    timestamps(type: :utc_datetime)
  end

  def changeset(tenant_module, attrs) do
    tenant_module
    |> cast(attrs, [:tenant_id, :module_id, :enabled, :user_id])
    |> validate_required([:tenant_id, :module_id])
    |> unique_constraint([:tenant_id, :module_id])
  end
end
