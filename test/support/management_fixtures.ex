defmodule OrangeBase.ManagementFixtures do
  @moduledoc """
  Fixtures for the management modules (users, roles, permissions, modules,
  notifications, attachments) and an RBAC helper to grant permissions.
  """

  alias OrangeBase.Repo

  alias OrangeBase.Accounts.{User, Role, Permission, RolePermission, UserRole}
  alias OrangeBase.Modules.Module
  alias OrangeBase.Notifications.Notification

  def unique_email, do: "user#{System.unique_integer([:positive])}@example.com"

  @doc "Inserts a confirmed, active user."
  def user_fixture(attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{
        "email" => unique_email(),
        "name" => "Test User",
        "status" => "active"
      })

    {:ok, user} =
      %User{}
      |> User.management_changeset(attrs)
      |> Repo.insert()

    user
  end

  def permission_fixture(attrs \\ %{}) do
    n = System.unique_integer([:positive])

    attrs =
      Enum.into(attrs, %{code: "feature.action#{n}", name: "Perm #{n}", module: "feature"})

    Repo.insert!(%Permission{code: attrs.code, name: attrs.name, module: attrs.module})
  end

  def role_fixture(attrs \\ %{}) do
    n = System.unique_integer([:positive])
    attrs = Enum.into(attrs, %{name: "Role #{n}", code: "role_#{n}"})
    Repo.insert!(%Role{name: attrs.name, code: attrs.code})
  end

  def module_fixture(attrs \\ %{}) do
    n = System.unique_integer([:positive])
    attrs = Enum.into(attrs, %{name: "Module #{n}", code: "module_#{n}", enabled: false})
    Repo.insert!(%Module{name: attrs.name, code: attrs.code, enabled: attrs.enabled})
  end

  def notification_fixture(user, attrs \\ %{}) do
    attrs =
      Enum.into(attrs, %{
        "user_id" => user.id,
        "title" => "Hello",
        "type" => "info",
        "channel" => "in_app"
      })

    {:ok, notification} =
      %Notification{}
      |> Notification.changeset(attrs)
      |> Repo.insert()

    notification
  end

  @doc """
  Creates a user that holds the given permission codes (via a fresh role).
  Returns the user.
  """
  def user_with_permissions(codes) when is_list(codes) do
    user = user_fixture()
    role = role_fixture()
    now = DateTime.utc_now() |> DateTime.truncate(:second)

    Repo.insert!(%UserRole{user_id: user.id, role_id: role.id})

    for code <- codes do
      perm =
        case Repo.get_by(Permission, code: code) do
          nil ->
            [mod | _] = String.split(code, ".")
            Repo.insert!(%Permission{code: code, name: code, module: mod})

          existing ->
            existing
        end

      Repo.insert!(%RolePermission{
        role_id: role.id,
        permission_id: perm.id,
        inserted_at: now,
        updated_at: now
      })
    end

    user
  end
end
