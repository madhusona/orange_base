defmodule OrangeBaseWeb.API.Notices.NoticeJSON do
  alias OrangeBase.Notices.Notice

  def index(%{notices: notices}) do
    %{data: Enum.map(notices, &data/1)}
  end

  def show(%{notice: notice}) do
    %{data: data(notice)}
  end

  def deleted(%{notices: notices}) do
    %{data: Enum.map(notices, &data/1)}
  end

  def data(%Notice{} = notice) do
    %{
      id: notice.id,
      title: notice.title,
      description: notice.description,
      deleted_at: notice.deleted_at,
      purge_after: notice.purge_after,
      inserted_at: notice.inserted_at,
      updated_at: notice.updated_at
    }
  end
end
