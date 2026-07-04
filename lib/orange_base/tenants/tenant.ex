defmodule OrangeBase.Tenants.Tenant do
  use Ecto.Schema
  import Ecto.Changeset

  @schema_prefix "public"            # always resolve in public, never a tenant schema
  @derive {Phoenix.Param, key: :schema_name}

  schema "tenants" do
    field :name, :string
    field :schema_name, :string
    field :status, :string, default: "active"
    timestamps(type: :utc_datetime)
  end

  def changeset(tenant, attrs) do
    tenant
    |> cast(attrs, [:name, :schema_name, :status])
    |> validate_required([:name, :schema_name])
    |> validate_format(:schema_name, ~r/^[a-z][a-z0-9_]{1,48}$/,
        message: "lowercase letters, digits, underscore; must start with a letter")
    |> unique_constraint(:schema_name)
    |> unique_constraint(:name)
  end
end