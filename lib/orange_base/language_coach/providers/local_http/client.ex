defmodule OrangeBase.LanguageCoach.Providers.LocalHttp.Client do
  def post_json(path, body) do
    Req.post(base_url() <> path, headers: headers(), json: body, receive_timeout: 120_000)
    |> normalize()
  end

  def post_multipart(path, fields) do
    Req.post(base_url() <> path,
      headers: auth_header(),
      form_multipart: fields,
      receive_timeout: 120_000
    )
    |> normalize()
  end

  defp normalize({:ok, %Req.Response{status: status, body: body}}) when status in 200..299,
    do: {:ok, body}

  defp normalize({:ok, %Req.Response{status: status, body: body}}),
    do: {:error, {:http_error, status, body}}

  defp normalize({:error, reason}), do: {:error, reason}
  defp base_url, do: System.fetch_env!("LANGUAGE_COACH_LOCAL_AI_URL")

  defp auth_header do
    case System.get_env("LANGUAGE_COACH_LOCAL_AI_TOKEN") do
      nil -> []
      token -> [{"authorization", "Bearer " <> token}]
    end
  end

  defp headers, do: [{"content-type", "application/json"} | auth_header()]
end
