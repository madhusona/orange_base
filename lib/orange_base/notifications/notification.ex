defmodule OrangeBase.Notifications.Notification do
  use Ecto.Schema
  import Ecto.Changeset

  @types ~w(info success warning error)
  @channels ~w(in_app email sms)
  @statuses ~w(pending delivered failed)

  schema "notifications" do
    field :user_id, :id
    field :title, :string
    field :body, :string
    field :type, :string, default: "info"
    field :channel, :string, default: "in_app"
    field :metadata, :map, default: %{}
    field :read_at, :utc_datetime
    field :delivered_at, :utc_datetime
    field :status, :string, default: "pending"

    field :deleted_at, :utc_datetime
    field :deleted_by_id, :id
    field :purge_after, :utc_datetime

    field :created_by_id, :id
    field :updated_by_id, :id

    timestamps(type: :utc_datetime)
  end

  def changeset(notification, attrs) do
    notification
    |> cast(attrs, [
      :user_id,
      :title,
      :body,
      :type,
      :channel,
      :metadata,
      :status,
      :read_at,
      :delivered_at,
      :created_by_id,
      :updated_by_id
    ])
    |> validate_required([:user_id, :title, :type, :channel])
    |> validate_length(:title, min: 1, max: 200)
    |> validate_inclusion(:type, @types)
    |> validate_inclusion(:channel, @channels)
    |> validate_inclusion(:status, @statuses)
    |> foreign_key_constraint(:user_id)
  end
end
