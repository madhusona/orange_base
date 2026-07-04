defmodule OrangeBase.Notices.Notice do
  use Ecto.Schema
  import Ecto.Changeset

  schema "notices" do
    field :title, :string
    field :description, :string

    field :deleted_at, :utc_datetime
    field :deleted_by_id, :id
    field :purge_after, :utc_datetime

    field :created_by_id, :id
    field :updated_by_id, :id

    timestamps(type: :utc_datetime)
  end

  def changeset(notice, attrs) do
    notice
    |> cast(attrs, [:title, :description, :created_by_id, :updated_by_id])
    |> validate_required([:title, :description])
    |> validate_length(:title, min: 2, max: 150)
    |> validate_length(:description, max: 5_000)
  end
end
