defmodule OrangeBaseWeb.Admin.UserLive.Index do
  use OrangeBaseWeb, :live_view

  alias OrangeBase.Users
  alias OrangeBase.Accounts.User

  on_mount {OrangeBaseWeb.UserAuth, :require_authenticated}

  @impl true
  def mount(_params, _session, socket) do
    users = Users.list_users()
    {:ok, assign(socket, users: users, search: "")}
  end

  @impl true
  def handle_event("search", %{"q" => query}, socket) do
    users =
      Users.list_users()
      |> Enum.filter(&String.contains?(&1.email, query))

    {:noreply, assign(socket, users: users, search: query)}
  end

  @impl true
  def render(assigns) do
    ~H"""
    <div>
      <h1 class="text-xl font-bold mb-4">Users</h1>

      <form phx-change="search">
        <input type="text" name="q" value={@search} placeholder="Search users..." />
      </form>

      <table class="mt-4 w-full border">
        <thead>
          <tr>
            <th class="border px-2 py-1">ID</th>
            <th class="border px-2 py-1">Email</th>
            <th class="border px-2 py-1">Actions</th>
          </tr>
        </thead>
        <tbody>
          <%= for user <- @users do %>
            <tr>
              <td class="border px-2 py-1"><%= user.id %></td>
              <td class="border px-2 py-1"><%= user.email %></td>
              <td class="border px-2 py-1">
                <.link navigate={~p"/admin/users/#{user.id}/edit"}>Edit</.link>
              </td>
            </tr>
          <% end %>
        </tbody>
      </table>

      <div class="mt-4">
        <.link navigate={~p"/admin/users/new"} class="btn btn-primary">New User</.link>
      </div>
    </div>
    """
  end
end