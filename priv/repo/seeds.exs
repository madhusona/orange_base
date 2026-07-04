alias OrangeBase.Accounts
alias OrangeBase.Repo
alias OrangeBase.Accounts.{Role, Permission, RolePermission, UserRole}

now = DateTime.utc_now() |> DateTime.truncate(:second)

create_user = fn email, password ->
  hashed_password = Bcrypt.hash_pwd_salt(password)

  case Accounts.get_user_by_email(email) do
    nil ->
      Repo.insert!(%OrangeBase.Accounts.User{
        email: email,
        hashed_password: hashed_password,
        confirmed_at: now
      })

    user ->
      user
      |> Ecto.Changeset.change(%{
        hashed_password: hashed_password,
        confirmed_at: user.confirmed_at || now
      })
      |> Repo.update!()
  end
end

create_role = fn name, code ->
  case Repo.get_by(Role, code: code) do
    nil -> Repo.insert!(%Role{name: name, code: code})
    role -> role
  end
end

create_permission = fn name, code, module_name ->
  case Repo.get_by(Permission, code: code) do
    nil ->
      Repo.insert!(%Permission{
        name: name,
        code: code,
        module: module_name
      })

    permission ->
      permission
  end
end

assign_permission_to_role = fn role, permission ->
  unless Repo.get_by(RolePermission, role_id: role.id, permission_id: permission.id) do
    Repo.insert!(%RolePermission{
      role_id: role.id,
      permission_id: permission.id
    })
  end
end

assign_role_to_user = fn user, role ->
  unless Repo.get_by(UserRole, user_id: user.id, role_id: role.id) do
    Repo.insert!(%UserRole{
      user_id: user.id,
      role_id: role.id
    })
  end
end

system_admin_role = create_role.("System Admin", "system_admin")
viewer_role = create_role.("Notices Viewer", "notices_viewer")
manager_role = create_role.("Notices Manager", "notices_manager")

notice_permissions = [
  create_permission.("View Notices", "notices.read", "notices"),
  create_permission.("Create Notices", "notices.create", "notices"),
  create_permission.("Update Notices", "notices.update", "notices"),
  create_permission.("Delete Notices", "notices.delete", "notices"),
  create_permission.("Restore Notices", "notices.restore", "notices")
]

read_permission = Repo.get_by!(Permission, code: "notices.read")

assign_permission_to_role.(viewer_role, read_permission)

Enum.each(notice_permissions, fn permission ->
  assign_permission_to_role.(manager_role, permission)
end)

Repo.all(Permission)
|> Enum.each(fn permission ->
  assign_permission_to_role.(system_admin_role, permission)
end)

manager_user = create_user.("notice.manager@example.com", "password123456")
viewer_user = create_user.("notice.viewer@example.com", "password123456")
admin_user = create_user.("admin@example.com", "password123456")

assign_role_to_user.(manager_user, manager_role)
assign_role_to_user.(viewer_user, viewer_role)
assign_role_to_user.(admin_user, system_admin_role)

IO.puts("Seed completed successfully.")
IO.puts("Admin:   admin@example.com / password123456")
IO.puts("Manager: notice.manager@example.com / password123456")
IO.puts("Viewer:  notice.viewer@example.com / password123456")
