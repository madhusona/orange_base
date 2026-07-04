defmodule OrangeBase.Repo.Migrations.CreateAttachments do
  use Ecto.Migration

  def change do
    create table(:attachments) do
      # polymorphic owner: any module's record (e.g. "notice", 42)
      add :owner_type, :string, null: false
      add :owner_id, :integer, null: false

      add :filename, :string, null: false
      add :content_type, :string
      add :byte_size, :integer, null: false, default: 0
      add :checksum, :string
      add :storage_key, :string, null: false
      add :metadata, :map, null: false, default: %{}

      # soft delete
      add :deleted_at, :utc_datetime
      add :deleted_by_id, :id
      add :purge_after, :utc_datetime

      add :created_by_id, :id
      add :updated_by_id, :id

      timestamps(type: :utc_datetime)
    end

    create index(:attachments, [:owner_type, :owner_id])
    create index(:attachments, [:deleted_at])
    create unique_index(:attachments, [:storage_key])
  end
end
