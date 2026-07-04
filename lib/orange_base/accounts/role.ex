defmodule OrangeBase.Accounts.Role do
  use Ecto.Schema
  import Ecto.Changeset

  schema "roles" do
    field :name, :string
    field :code, :string
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(role, attrs, user_scope) do
    role
    |> cast(attrs, [:name, :code])
    |> validate_required([:name, :code])
    |> put_change(:user_id, user_scope.user.id)
  end
end
