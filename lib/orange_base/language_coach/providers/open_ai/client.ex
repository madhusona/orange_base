defmodule OrangeBase.LanguageCoach.Providers.OpenAI.Client do
  @base_url "https://api.openai.com/v1"

  def post_json(path, body) do
    Req.post(url(path), headers: headers(), json: body, receive_timeout: 90_000)
    |> normalize_json()
  end

  def post_audio(path, fields) do
    Req.post(url(path), headers: auth_header(), form_multipart: fields, receive_timeout: 120_000)
    |> normalize_json()
  end

  def post_binary(path, body) do
    case Req.post(url(path), headers: headers(), json: body, receive_timeout: 120_000) do
      {:ok, %Req.Response{status: status, body: data, headers: response_headers}}
      when status in 200..299 ->
        {:ok, %{binary: data, request_id: header(response_headers, "x-request-id")}}

      {:ok, %Req.Response{status: status, body: body}} ->
        {:error, {:http_error, status, body}}

      {:error, reason} ->
        {:error, reason}
    end
  end

  defp normalize_json({:ok, %Req.Response{status: status, body: body, headers: hs}})
       when status in 200..299,
       do: {:ok, %{body: body, request_id: header(hs, "x-request-id")}}

  defp normalize_json({:ok, %Req.Response{status: status, body: body}}),
    do: {:error, {:http_error, status, body}}

  defp normalize_json({:error, reason}), do: {:error, reason}

  defp headers,
    do: [{"authorization", "Bearer " <> api_key()}, {"content-type", "application/json"}]

  defp auth_header, do: [{"authorization", "Bearer " <> api_key()}]
  defp api_key, do: System.fetch_env!("OPENAI_API_KEY")
  defp url(path), do: @base_url <> path

  defp header(headers, key),
    do: headers |> Enum.find_value(fn {k, v} -> if String.downcase(k) == key, do: v end)
end
