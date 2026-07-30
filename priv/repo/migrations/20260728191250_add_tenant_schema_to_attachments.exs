defmodule OrangeBase.Repo.Migrations.AddTenantSchemaToAttachments do
  use Ecto.Migration

  def change do
    alter table(:attachments) do
      add :tenant_schema, :string
    end

    create index(
             :attachments,
             [:tenant_schema, :owner_type, :owner_id],
             name: :attachments_tenant_owner_index
           )
  end
end
