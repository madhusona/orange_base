defmodule OrangeBase.Logging.ApiRequestLog do
  use Ecto.Schema
  import Ecto.Changeset

  schema "api_request_logs" do
    field :user_id, :integer
    field :method, :string
    field :path, :string
    field :status, :integer
    field :duration_ms, :integer
    field :ip_address, :string
    field :user_agent, :string

    timestamps(type: :utc_datetime, updated_at: false)
  end

  def changeset(request_log, attrs) do
    request_log
    |> cast(attrs, [:user_id, :method, :path, :status, :duration_ms, :ip_address, :user_agent])
    |> validate_required([:method, :path])
  end
end
