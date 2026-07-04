defmodule OrangeBase.Repo.Migrations.CreateAuditLogs do
  use Ecto.Migration

  def change do
    create table(:audit_logs) do
      add :user_id, references(:users, on_delete: :nilify_all)
      add :action, :string, null: false
      add :module, :string, null: false
      add :entity, :string
      add :entity_id, :string
      add :metadata, :map, default: %{}
      add :ip_address, :string
      add :user_agent, :text

      timestamps(type: :utc_datetime, updated_at: false)
    end

    create index(:audit_logs, [:user_id])
    create index(:audit_logs, [:module])
    create index(:audit_logs, [:action])
    create index(:audit_logs, [:inserted_at])
  end
end
