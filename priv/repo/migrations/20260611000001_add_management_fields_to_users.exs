defmodule OrangeBase.Repo.Migrations.AddManagementFieldsToUsers do
  use Ecto.Migration

  def change do
    alter table(:users) do
      add_if_not_exists :name, :string
      add_if_not_exists :status, :string, default: "active", null: false

      # soft delete
      add_if_not_exists :deleted_at, :utc_datetime
      add_if_not_exists :deleted_by_id, :id
      add_if_not_exists :purge_after, :utc_datetime

      # audit trail
      add_if_not_exists :created_by_id, :id
      add_if_not_exists :updated_by_id, :id
    end

    create_if_not_exists index(:users, [:deleted_at])
    create_if_not_exists index(:users, [:status])
  end
end
