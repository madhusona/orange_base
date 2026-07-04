defmodule OrangeBaseWeb.API.Audit.AuditController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.AuditLogs

  action_fallback OrangeBaseWeb.FallbackController

  def index(conn, params) do
    render(conn, :index, page: AuditLogs.list_audit_logs(params))
  end

  def show(conn, %{"id" => id}) do
    render(conn, :show, log: AuditLogs.get_audit_log!(id))
  end
end
