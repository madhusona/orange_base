defmodule OrangeBase.Attachments.Attachment do
  use Ecto.Schema
  import Ecto.Changeset

  schema "attachments" do
    field :owner_type, :string
    field :owner_id, :integer

    field :filename, :string
    field :content_type, :string
    field :byte_size, :integer, default: 0
    field :checksum, :string
    field :storage_key, :string
    field :metadata, :map, default: %{}

    field :deleted_at, :utc_datetime
    field :deleted_by_id, :id
    field :purge_after, :utc_datetime

    field :created_by_id, :id
    field :updated_by_id, :id

    timestamps(type: :utc_datetime)
  end

  @max_bytes 25 * 1024 * 1024

  def changeset(attachment, attrs) do
    attachment
    |> cast(attrs, [
      :owner_type,
      :owner_id,
      :filename,
      :content_type,
      :byte_size,
      :checksum,
      :storage_key,
      :metadata,
      :created_by_id,
      :updated_by_id
    ])
    |> validate_required([:owner_type, :owner_id, :filename, :storage_key, :byte_size])
    |> validate_length(:filename, min: 1, max: 255)
    |> validate_number(:byte_size, greater_than: 0, less_than_or_equal_to: @max_bytes)
    |> unique_constraint(:storage_key)
  end

  def max_bytes, do: @max_bytes
end
