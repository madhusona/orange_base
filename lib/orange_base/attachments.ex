defmodule OrangeBase.Attachments do
  @moduledoc """
  File Attachment Framework.

  Polymorphic attachments: any record in any module is identified by
  (`owner_type`, `owner_id`) — e.g. {"notice", 42}. Blob bytes go to
  `Attachments.Storage`; metadata rows are soft-deletable.
  """

  import Ecto.Query, warn: false

  alias OrangeBase.Repo
  alias OrangeBase.Common.SoftDelete
  alias OrangeBase.Attachments.{Attachment, Storage}

  @doc """
  Attaches an uploaded file to an owner record.

  `upload` is a map with :binary (raw bytes), :filename, :content_type.
  Stores the blob, then records the metadata row. Rolls back the blob if
  the DB insert fails.
  """
  def attach(owner_type, owner_id, upload, current_user) do
    binary = upload[:binary] || upload["binary"]
    filename = upload[:filename] || upload["filename"] || "file"
    content_type = upload[:content_type] || upload["content_type"]

    with {:ok, storage_key} <- Storage.put(binary, filename: filename) do
      attrs = %{
        "owner_type" => to_string(owner_type),
        "owner_id" => owner_id,
        "filename" => filename,
        "content_type" => content_type,
        "byte_size" => byte_size(binary),
        "checksum" => :crypto.hash(:sha256, binary) |> Base.encode16(case: :lower),
        "storage_key" => storage_key,
        "created_by_id" => current_user && current_user.id,
        "updated_by_id" => current_user && current_user.id
      }

      case %Attachment{} |> Attachment.changeset(attrs) |> Repo.insert() do
        {:ok, attachment} ->
          {:ok, attachment}

        {:error, changeset} ->
          Storage.delete(storage_key)
          {:error, changeset}
      end
    end
  end

  def list_for(owner_type, owner_id) do
    Attachment
    |> SoftDelete.active()
    |> where([a], a.owner_type == ^to_string(owner_type) and a.owner_id == ^owner_id)
    |> order_by([a], desc: a.inserted_at)
    |> Repo.all()
  end

  def get!(id) do
    Attachment
    |> SoftDelete.active()
    |> Repo.get!(id)
  end

  @doc "Returns {:ok, binary} of the stored blob."
  def download(%Attachment{storage_key: key}), do: Storage.fetch(key)

  @doc "Soft-deletes the metadata row; blob is purged later by a cleanup job."
  def delete_attachment(%Attachment{} = attachment, current_user) do
    attachment
    |> SoftDelete.soft_delete_changeset(current_user)
    |> Repo.update()
  end

  @doc "Hard-deletes blob + row. Use for the eventual purge job."
  def purge(%Attachment{} = attachment) do
    Storage.delete(attachment.storage_key)
    Repo.delete(attachment)
  end
end
