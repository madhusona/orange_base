defmodule OrangeBase.Repo.Migrations.CreateApiRequestLogs do
  use Ecto.Migration

  def change do
    create table(:api_request_logs) do
      add :user_id, references(:users, on_delete: :nilify_all)
      add :method, :string, null: false
      add :path, :text, null: false
      add :status, :integer
      add :duration_ms, :integer
      add :ip_address, :string
      add :user_agent, :text

      timestamps(type: :utc_datetime, updated_at: false)
    end

    create index(:api_request_logs, [:user_id])
    create index(:api_request_logs, [:status])
    create index(:api_request_logs, [:inserted_at])
  end
end
