defmodule OrangeBaseWeb.PageController do
  use OrangeBaseWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
