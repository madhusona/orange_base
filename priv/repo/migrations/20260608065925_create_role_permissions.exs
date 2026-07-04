defmodule OrangeBase.Repo.Migrations.CreateRolePermissions do
  use Ecto.Migration

  def change do
    create table(:role_permissions) do
      add :role_id, references(:roles, on_delete: :nothing)
      add :permission_id, references(:permissions, on_delete: :nothing)
      add :user_id, references(:users, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:role_permissions, [:user_id])

    create index(:role_permissions, [:role_id])
    create index(:role_permissions, [:permission_id])
  end
end
