defmodule OrangeBase.Repo.Migrations.CreateTenantNotices do
  use Ecto.Migration

  def change do
    create_if_not_exists table(:notices) do
      add :title, :string
      add :description, :string

      add :deleted_at, :utc_datetime
      add :deleted_by_id, :bigint
      add :purge_after, :utc_datetime

      add :created_by_id, :bigint
      add :updated_by_id, :bigint

      timestamps(type: :utc_datetime)
    end

    create_if_not_exists index(:notices, [:created_by_id])
    create_if_not_exists index(:notices, [:updated_by_id])
    create_if_not_exists index(:notices, [:deleted_at])
  end
end
