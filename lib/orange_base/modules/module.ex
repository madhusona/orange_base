defmodule OrangeBase.Modules.Module do
  use Ecto.Schema
  import Ecto.Changeset

  schema "modules" do
    field :name, :string
    field :code, :string
    field :enabled, :boolean, default: false
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(module, attrs, user_scope) do
    module
    |> cast(attrs, [:name, :code, :enabled])
    |> validate_required([:name, :code, :enabled])
    |> put_change(:user_id, user_scope.user.id)
  end
end
