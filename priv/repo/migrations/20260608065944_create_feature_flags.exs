defmodule OrangeBase.Repo.Migrations.CreateFeatureFlags do
  use Ecto.Migration

  def change do
    create table(:feature_flags) do
      add :module_code, :string
      add :feature_key, :string
      add :enabled, :boolean, default: false, null: false
      add :user_id, references(:users, on_delete: :delete_all)

      timestamps(type: :utc_datetime)
    end

    create index(:feature_flags, [:user_id])
  end
end
