defmodule OrangeBaseWeb.Plugs.ApiRequestLogger do
  import Plug.Conn
  require Logger

  alias OrangeBase.Audit

  def init(opts), do: opts

  def call(conn, _opts) do
    start_time = System.monotonic_time(:millisecond)

    register_before_send(conn, fn conn ->
      duration_ms = System.monotonic_time(:millisecond) - start_time
      user = conn.assigns[:current_user]

      log_params = %{
        user_id: if(user, do: user.id, else: nil),
        method: conn.method,
        path: conn.request_path,
        status: conn.status || 0,
        duration_ms: duration_ms,
        ip_address: remote_ip(conn),
        user_agent: get_req_header(conn, "user-agent") |> List.first()
      }

      safe_log_request(log_params)

      Logger.info(
        "[API] #{conn.method} #{conn.request_path} status=#{conn.status} duration=#{duration_ms}ms user_id=#{log_params.user_id}"
      )

      conn
    end)
  end

  defp safe_log_request(params) do
    Audit.create_api_request_log(params)
  rescue
    error ->
      Logger.error("Failed to write API request log: #{inspect(error)}")
      :error
  end

  defp remote_ip(conn) do
    conn.remote_ip
    |> Tuple.to_list()
    |> Enum.join(".")
  rescue
    _ -> nil
  end
end
