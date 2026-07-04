defmodule OrangeBase.Audit do
  @moduledoc "Business/security audit logging. Use this for create/update/delete/restore/login/permission events."

  alias OrangeBase.Repo
  alias OrangeBase.Audit.AuditLog

  def log(attrs) when is_map(attrs) do
    %AuditLog{}
    |> AuditLog.changeset(attrs)
    |> Repo.insert()
  end

  def log!(attrs) when is_map(attrs) do
    %AuditLog{}
    |> AuditLog.changeset(attrs)
    |> Repo.insert!()
  end

  def log_from_conn(conn, attrs) do
    user = conn.assigns[:current_user]

    attrs
    |> Map.put_new(:user_id, if(user, do: user.id, else: nil))
    |> Map.put_new(:ip_address, remote_ip(conn))
    |> Map.put_new(:user_agent, get_user_agent(conn))
    |> log()
  end

  defp remote_ip(conn) do
    conn.remote_ip
    |> :inet.ntoa()
    |> to_string()
  rescue
    _ -> nil
  end

  defp get_user_agent(conn) do
    conn
    |> Plug.Conn.get_req_header("user-agent")
    |> List.first()
  end
end
