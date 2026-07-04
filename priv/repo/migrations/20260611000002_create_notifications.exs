defmodule OrangeBase.Repo.Migrations.CreateNotifications do
  use Ecto.Migration

  def change do
    create table(:notifications) do
      add :user_id, references(:users, on_delete: :delete_all), null: false
      add :title, :string, null: false
      add :body, :text
      add :type, :string, null: false, default: "info"
      add :channel, :string, null: false, default: "in_app"
      add :metadata, :map, null: false, default: %{}
      add :read_at, :utc_datetime
      add :delivered_at, :utc_datetime
      add :status, :string, null: false, default: "pending"

      # soft delete
      add :deleted_at, :utc_datetime
      add :deleted_by_id, :id
      add :purge_after, :utc_datetime

      add :created_by_id, :id
      add :updated_by_id, :id

      timestamps(type: :utc_datetime)
    end

    create index(:notifications, [:user_id])
    create index(:notifications, [:read_at])
    create index(:notifications, [:status])
    create index(:notifications, [:deleted_at])
  end
end
