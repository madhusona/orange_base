defmodule OrangeBase.Accounts.User do
  use Ecto.Schema
  import Ecto.Changeset

  schema "users" do
    field :email, :string
    field :password, :string, virtual: true, redact: true
    field :hashed_password, :string, redact: true
    field :confirmed_at, :utc_datetime
    field :authenticated_at, :utc_datetime, virtual: true

    # --- User Management fields ---
    field :name, :string
    field :status, :string, default: "active"

    # soft delete (Common.SoftDelete contract)
    field :deleted_at, :utc_datetime
    field :deleted_by_id, :id
    field :purge_after, :utc_datetime

    # audit trail
    field :created_by_id, :id
    field :updated_by_id, :id

    belongs_to :tenant, OrangeBase.Tenants.Tenant

    timestamps(type: :utc_datetime)
  end

  @statuses ~w(active suspended)

  @doc """
  Changeset used by the User Management module (admin-created users).

  Unlike `email_changeset/3` (self-registration), this lets an admin set the
  name/status and optionally an initial password in one step.
  """
  def management_changeset(user, attrs, opts \\ []) do
    user
    |> cast(attrs, [:email, :name, :status, :tenant_id, :created_by_id, :updated_by_id])
    |> validate_required([:email])
    |> validate_format(:email, ~r/^[^@,;\s]+@[^@,;\s]+$/,
      message: "must have the @ sign and no spaces"
    )
    |> validate_length(:email, max: 160)
    |> validate_inclusion(:status, @statuses)
    |> unsafe_validate_unique(:email, OrangeBase.Repo)
    |> unique_constraint(:email)
    |> maybe_put_password(attrs, opts)
  end

  defp maybe_put_password(changeset, attrs, opts) do
    pw = attrs["password"] || attrs[:password]

    if is_binary(pw) and pw != "" do
      changeset
      |> put_change(:password, pw)
      |> validate_length(:password, min: 12, max: 72)
      |> maybe_hash_password(opts)
    else
      changeset
    end
  end

  @doc """
  A user changeset for registering or changing the email.
  """
  def email_changeset(user, attrs, opts \\ []) do
    user
    |> cast(attrs, [:email])
    |> validate_email(opts)
  end

  defp validate_email(changeset, opts) do
    changeset =
      changeset
      |> validate_required([:email])
      |> validate_format(:email, ~r/^[^@,;\s]+@[^@,;\s]+$/,
        message: "must have the @ sign and no spaces"
      )
      |> validate_length(:email, max: 160)

    if Keyword.get(opts, :validate_unique, true) do
      changeset
      |> unsafe_validate_unique(:email, OrangeBase.Repo)
      |> unique_constraint(:email)
      |> validate_email_changed()
    else
      changeset
    end
  end

  defp validate_email_changed(changeset) do
    if get_field(changeset, :email) && get_change(changeset, :email) == nil do
      add_error(changeset, :email, "did not change")
    else
      changeset
    end
  end

  @doc """
  A user changeset for changing the password.
  """
  def password_changeset(user, attrs, opts \\ []) do
    user
    |> cast(attrs, [:password])
    |> validate_confirmation(:password, message: "does not match password")
    |> validate_password(opts)
  end

  defp validate_password(changeset, opts) do
    changeset
    |> validate_required([:password])
    |> validate_length(:password, min: 12, max: 72)
    |> maybe_hash_password(opts)
  end

  defp maybe_hash_password(changeset, opts) do
    hash_password? = Keyword.get(opts, :hash_password, true)
    password = get_change(changeset, :password)

    if hash_password? && password && changeset.valid? do
      changeset
      |> validate_length(:password, max: 72, count: :bytes)
      |> put_change(:hashed_password, Bcrypt.hash_pwd_salt(password))
      |> delete_change(:password)
    else
      changeset
    end
  end

  @doc """
  Confirms the account by setting `confirmed_at`.
  """
  def confirm_changeset(user) do
    now = DateTime.utc_now(:second)
    change(user, confirmed_at: now)
  end

  @doc """
  Verifies the password.
  """
  def valid_password?(%OrangeBase.Accounts.User{hashed_password: hashed_password}, password)
      when is_binary(hashed_password) and byte_size(password) > 0 do
    Bcrypt.verify_pass(password, hashed_password)
  end

  def valid_password?(_, _) do
    Bcrypt.no_user_verify()
    false
  end
end
