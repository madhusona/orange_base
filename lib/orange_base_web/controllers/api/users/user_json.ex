defmodule OrangeBaseWeb.API.Users.UserJSON do
  alias OrangeBase.Accounts.User

  def index(%{page: %{data: users, meta: meta}}) do
    %{data: Enum.map(users, &data/1), meta: meta}
  end

  def show(%{user: user}), do: %{data: data(user)}

  def data(%User{} = user) do
    %{
      id: user.id,
      email: user.email,
      name: user.name,
      status: user.status,
      confirmed_at: user.confirmed_at,
      deleted_at: user.deleted_at,
      purge_after: user.purge_after,
      inserted_at: user.inserted_at,
      updated_at: user.updated_at
    }
  end
end
