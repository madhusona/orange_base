defmodule OrangeBaseWeb.API.Audit.AuditJSON do
  alias OrangeBase.Audit.AuditLog

  def index(%{page: %{data: logs, meta: meta}}) do
    %{data: Enum.map(logs, &data/1), meta: meta}
  end

  def show(%{log: log}), do: %{data: data(log)}

  def data(%AuditLog{} = a) do
    %{
      id: a.id,
      user_id: a.user_id,
      action: a.action,
      module: a.module,
      entity: a.entity,
      entity_id: a.entity_id,
      metadata: a.metadata,
      ip_address: a.ip_address,
      user_agent: a.user_agent,
      inserted_at: a.inserted_at
    }
  end
end
