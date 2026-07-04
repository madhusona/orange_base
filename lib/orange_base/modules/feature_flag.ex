defmodule OrangeBase.Modules.FeatureFlag do
  use Ecto.Schema
  import Ecto.Changeset

  schema "feature_flags" do
    field :module_code, :string
    field :feature_key, :string
    field :enabled, :boolean, default: false
    field :user_id, :id

    timestamps(type: :utc_datetime)
  end

  @doc false
  def changeset(feature_flag, attrs, user_scope) do
    feature_flag
    |> cast(attrs, [:module_code, :feature_key, :enabled])
    |> validate_required([:module_code, :feature_key, :enabled])
    |> put_change(:user_id, user_scope.user.id)
  end
end
