defmodule OrangeBaseWeb.API.Attachments.AttachmentJSON do
  alias OrangeBase.Attachments.Attachment

  def index(%{attachments: attachments}) do
    %{data: Enum.map(attachments, &data/1)}
  end

  def show(%{attachment: attachment}), do: %{data: data(attachment)}

  def data(%Attachment{} = a) do
    %{
      id: a.id,
      owner_type: a.owner_type,
      owner_id: a.owner_id,
      filename: a.filename,
      content_type: a.content_type,
      byte_size: a.byte_size,
      checksum: a.checksum,
      metadata: a.metadata,
      inserted_at: a.inserted_at
    }
  end
end
