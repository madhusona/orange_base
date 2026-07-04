defmodule OrangeBase.Attachments.Storage do
  @moduledoc """
  Pluggable blob storage for the File Attachment Framework.

  The default implementation writes to local disk under a configurable root
  (`:orange_base, OrangeBase.Attachments.Storage, root: "...")`). Swap this
  module out for an S3-backed one in production by implementing the same
  three functions.
  """

  @doc "Stores binary content under a generated key. Returns {:ok, storage_key}."
  def put(binary, opts \\ []) when is_binary(binary) do
    key = opts[:key] || generate_key(opts[:filename] || "file")
    path = path_for(key)

    with :ok <- File.mkdir_p(Path.dirname(path)),
         :ok <- File.write(path, binary) do
      {:ok, key}
    end
  end

  @doc "Reads binary content for a key."
  def fetch(key) do
    File.read(path_for(key))
  end

  @doc "Deletes the blob for a key (idempotent)."
  def delete(key) do
    case File.rm(path_for(key)) do
      :ok -> :ok
      {:error, :enoent} -> :ok
      other -> other
    end
  end

  def generate_key(filename) do
    ext = Path.extname(filename)
    rand = :crypto.strong_rand_bytes(16) |> Base.url_encode64(padding: false)
    "#{Date.utc_today() |> Date.to_iso8601()}/#{rand}#{ext}"
  end

  defp path_for(key), do: Path.join(root(), key)

  defp root do
    :orange_base
    |> Application.get_env(__MODULE__, [])
    |> Keyword.get(:root, Path.join(System.tmp_dir!(), "orange_base_uploads"))
  end
end
