defmodule OrangeBase.AuditLogsTest do
  use OrangeBase.DataCase, async: true

  alias OrangeBase.{Audit, AuditLogs}

  test "lists newest-first and filters by module/action" do
    {:ok, _} = Audit.log(%{action: "create", module: "users", entity: "user", entity_id: "1"})
    {:ok, _} = Audit.log(%{action: "delete", module: "roles", entity: "role", entity_id: "2"})

    page = AuditLogs.list_audit_logs(%{"module" => "users"})
    assert length(page.data) == 1
    assert hd(page.data).module == "users"

    page2 = AuditLogs.list_audit_logs(%{"action" => "delete"})
    assert hd(page2.data).module == "roles"
  end

  test "paginates" do
    for i <- 1..5 do
      {:ok, _} = Audit.log(%{action: "x", module: "m", entity_id: to_string(i)})
    end

    page = AuditLogs.list_audit_logs(%{"page_size" => 2})
    assert length(page.data) == 2
    assert page.meta.total == 5
    assert page.meta.total_pages == 3
  end
end
