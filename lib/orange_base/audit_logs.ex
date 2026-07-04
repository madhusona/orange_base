defmodule OrangeBase.AuditLogs do
  @moduledoc """
  Audit Log Viewer module.

  Read-only, filterable + paginated access to `Audit.AuditLog` rows.
  Writing audit entries stays in `OrangeBase.Audit`; this module never mutates.
  """

  import Ecto.Query, warn: false

  alias OrangeBase.Repo
  alias OrangeBase.Audit.AuditLog
  alias OrangeBase.Core.Pagination

  @doc """
  Lists audit logs newest-first. Supported filter params (all optional):
  "user_id", "module", "action", "entity", "entity_id", "from", "to" (ISO8601).
  """
  def list_audit_logs(params \\ %{}) do
    AuditLog
    |> filter(params)
    |> order_by([a], desc: a.inserted_at)
    |> Pagination.paginate(params)
  end

  def get_audit_log!(id), do: Repo.get!(AuditLog, id)

  defp filter(query, params) do
    query
    |> eq(:user_id, params["user_id"])
    |> eq(:module, params["module"])
    |> eq(:action, params["action"])
    |> eq(:entity, params["entity"])
    |> eq(:entity_id, params["entity_id"])
    |> after_date(params["from"])
    |> before_date(params["to"])
  end

  defp eq(query, _field, nil), do: query
  defp eq(query, _field, ""), do: query
  defp eq(query, field, value), do: where(query, [a], field(a, ^field) == ^value)

  defp after_date(query, nil), do: query
  defp after_date(query, ""), do: query

  defp after_date(query, iso) do
    case DateTime.from_iso8601(iso) do
      {:ok, dt, _} -> where(query, [a], a.inserted_at >= ^dt)
      _ -> query
    end
  end

  defp before_date(query, nil), do: query
  defp before_date(query, ""), do: query

  defp before_date(query, iso) do
    case DateTime.from_iso8601(iso) do
      {:ok, dt, _} -> where(query, [a], a.inserted_at <= ^dt)
      _ -> query
    end
  end
end
