defmodule OrangeBaseWeb.API.Attachments.AttachmentController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.{Attachments, Audit}
  alias OrangeBase.Attachments.Attachment

  action_fallback OrangeBaseWeb.FallbackController

  # GET /api/attachments?owner_type=notice&owner_id=42
  def index(conn, %{"owner_type" => owner_type, "owner_id" => owner_id}) do
    attachments = Attachments.list_for(owner_type, owner_id)
    render(conn, :index, attachments: attachments)
  end

  # POST /api/attachments   multipart: owner_type, owner_id, file
  def create(conn, %{"owner_type" => owner_type, "owner_id" => owner_id, "file" => upload}) do
    %Plug.Upload{path: path, filename: filename, content_type: content_type} = upload
    binary = File.read!(path)

    upload_map = %{binary: binary, filename: filename, content_type: content_type}

    with {:ok, %Attachment{} = attachment} <-
           Attachments.attach(owner_type, owner_id, upload_map, conn.assigns.current_user) do
      Audit.log_from_conn(conn, %{
        action: "create",
        module: "attachments",
        entity: "attachment",
        entity_id: to_string(attachment.id),
        metadata: %{owner_type: owner_type, owner_id: owner_id}
      })

      conn
      |> put_status(:created)
      |> render(:show, attachment: attachment)
    end
  end

  def show(conn, %{"id" => id}) do
    render(conn, :show, attachment: Attachments.get!(id))
  end

  # GET /api/attachments/:id/download
  def download(conn, %{"id" => id}) do
    attachment = Attachments.get!(id)

    with {:ok, binary} <- Attachments.download(attachment) do
      conn
      |> put_resp_content_type(attachment.content_type || "application/octet-stream")
      |> put_resp_header(
        "content-disposition",
        ~s(attachment; filename="#{attachment.filename}")
      )
      |> send_resp(200, binary)
    end
  end

  def delete(conn, %{"id" => id}) do
    attachment = Attachments.get!(id)

    with {:ok, _} <- Attachments.delete_attachment(attachment, conn.assigns.current_user) do
      Audit.log_from_conn(conn, %{
        action: "delete",
        module: "attachments",
        entity: "attachment",
        entity_id: to_string(attachment.id)
      })

      send_resp(conn, :no_content, "")
    end
  end
end
