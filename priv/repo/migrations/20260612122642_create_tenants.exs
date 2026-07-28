defmodule OrangeBase.Repo.Migrations.CreateTenants do
  use Ecto.Migration

  def change do
    create table(:tenants) do
      add :name, :string, null: false
      add :schema_name, :string, null: false
      add :status, :string, null: false, default: "active"
      timestamps(type: :utc_datetime)
    end

    create unique_index(:tenants, [:schema_name])
    create unique_index(:tenants, [:name])
  end
end
