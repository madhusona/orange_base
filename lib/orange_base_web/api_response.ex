defmodule OrangeBaseWeb.APIResponse do
  import Plug.Conn
  import Phoenix.Controller

  def success(conn, data, status \\ :ok, meta \\ nil) do
    body = %{success: true, data: data}
    body = if meta, do: Map.put(body, :meta, meta), else: body

    conn
    |> put_status(status)
    |> json(body)
  end

  def error(conn, code, message, status \\ :bad_request, details \\ nil) do
    body = %{
      success: false,
      error: %{
        code: code,
        message: message
      }
    }

    body = if details, do: put_in(body, [:error, :details], details), else: body

    conn
    |> put_status(status)
    |> json(body)
  end
end
