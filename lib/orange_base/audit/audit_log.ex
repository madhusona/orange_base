defmodule OrangeBase.Audit.AuditLog do
  use Ecto.Schema
  import Ecto.Changeset

  schema "audit_logs" do
    field :action, :string
    field :module, :string
    field :entity, :string
    field :entity_id, :string
    field :metadata, :map, default: %{}
    field :ip_address, :string
    field :user_agent, :string
    field :user_id, :integer

    timestamps(type: :utc_datetime, updated_at: false)
  end

  def changeset(audit_log, attrs) do
    audit_log
    |> cast(attrs, [
      :user_id,
      :action,
      :module,
      :entity,
      :entity_id,
      :metadata,
      :ip_address,
      :user_agent
    ])
    |> validate_required([:action, :module])
  end
end
