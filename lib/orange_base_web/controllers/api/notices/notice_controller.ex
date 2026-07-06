defmodule OrangeBaseWeb.API.Notices.NoticeController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.Notices

  
  alias OrangeBaseWeb.OpenApi.Operations.NoticeOperation

  action_fallback OrangeBaseWeb.FallbackController

  def open_api_operation(action) do
    NoticeOperation.operation(action)
  end
  

  def index(conn, _params) do
    notices = Notices.list_notices()
    render(conn, :index, notices: notices)
  end

  def deleted(conn, _params) do
    notices = Notices.list_deleted_notices()
    render(conn, :deleted, notices: notices)
  end

  def create(conn, %{"notice" => notice_params}) do
    current_user = conn.assigns.current_user

    with {:ok, notice} <- Notices.create_notice(notice_params, current_user) do
      conn
      |> put_status(:created)
      |> render(:show, notice: notice)
    end
  end

  def show(conn, %{"id" => id}) do
    notice = Notices.get_notice!(id)
    render(conn, :show, notice: notice)
  end

  def update(conn, %{"id" => id, "notice" => notice_params}) do
    current_user = conn.assigns.current_user
    notice = Notices.get_notice!(id)

    with {:ok, notice} <- Notices.update_notice(notice, notice_params, current_user) do
      render(conn, :show, notice: notice)
    end
  end

  def delete(conn, %{"id" => id}) do
    current_user = conn.assigns.current_user
    notice = Notices.get_notice!(id)

    with {:ok, _notice} <- Notices.delete_notice(notice, current_user) do
      send_resp(conn, :no_content, "")
    end
  end

  def restore(conn, %{"id" => id}) do
    current_user = conn.assigns.current_user
    notice = Notices.get_deleted_notice!(id)

    with {:ok, notice} <- Notices.restore_notice(notice, current_user) do
      render(conn, :show, notice: notice)
    end
  end
end
