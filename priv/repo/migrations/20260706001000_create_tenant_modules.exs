defmodule OrangeBase.Repo.Migrations.CreateTenantModules do
  use Ecto.Migration

  def change do
    create table(:tenant_modules) do
      add :tenant_id, references(:tenants, on_delete: :delete_all), null: false
      add :module_id, references(:modules, on_delete: :delete_all), null: false
      add :enabled, :boolean, default: false, null: false
      add :user_id, references(:users, on_delete: :nilify_all)

      timestamps(type: :utc_datetime)
    end

    create unique_index(:tenant_modules, [:tenant_id, :module_id])
    create index(:tenant_modules, [:tenant_id])
    create index(:tenant_modules, [:module_id])
    create index(:tenant_modules, [:enabled])
  end
end
