defmodule OrangeBase.Repo.Migrations.CreateNotices do
  use Ecto.Migration

  def change do
    create table(:notices) do
      add :title, :string, null: false
      add :description, :text

      add :created_by_id, references(:users, on_delete: :nilify_all)
      add :updated_by_id, references(:users, on_delete: :nilify_all)
      add :deleted_by_id, references(:users, on_delete: :nilify_all)

      add :deleted_at, :utc_datetime
      add :purge_after, :utc_datetime

      timestamps(type: :utc_datetime)
    end

    create index(:notices, [:deleted_at])
    create index(:notices, [:purge_after])
  end
end
