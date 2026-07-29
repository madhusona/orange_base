defmodule OrangeBase.Attachments do
  @moduledoc """
  Core file attachment framework.

  Attachment metadata is stored in the shared `public.attachments` table.
  """

  import Ecto.Query, warn: false

  alias OrangeBase.Repo
  alias OrangeBase.Common.SoftDelete
  alias OrangeBase.Attachments.{Attachment, Storage}

  @prefix "public"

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
        "checksum" =>
          :crypto.hash(:sha256, binary)
          |> Base.encode16(case: :lower),
        "storage_key" => storage_key,
        "created_by_id" => current_user && current_user.id,
        "updated_by_id" => current_user && current_user.id
      }

      result =
        %Attachment{}
        |> Attachment.changeset(attrs)
        |> Repo.insert(prefix: @prefix)

      case result do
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
    |> where(
      [attachment],
      attachment.owner_type == ^to_string(owner_type) and
        attachment.owner_id == ^owner_id
    )
    |> order_by([attachment], desc: attachment.inserted_at)
    |> Repo.all(prefix: @prefix)
  end

  def get!(id) do
    Attachment
    |> SoftDelete.active()
    |> Repo.get!(id, prefix: @prefix)
  end

  def download(%Attachment{storage_key: storage_key}) do
    Storage.fetch(storage_key)
  end

  def delete_attachment(%Attachment{} = attachment, current_user) do
    attachment
    |> SoftDelete.soft_delete_changeset(current_user)
    |> Repo.update(prefix: @prefix)
  end

  def purge(%Attachment{} = attachment) do
    Storage.delete(attachment.storage_key)
    Repo.delete(attachment, prefix: @prefix)
  end
end
