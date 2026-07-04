defmodule OrangeBase.Accounts.Permission do
  use Ecto.Schema
  import Ecto.Changeset

  schema "permissions" do
    field :name, :string
    field :code, :string
    field :module, :string
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(permission, attrs, user_scope) do
    permission
    |> cast(attrs, [:name, :code, :module])
    |> validate_required([:name, :code, :module])
    |> put_change(:user_id, user_scope.user.id)
  end
end
