alias OrangeBase.Accounts
alias OrangeBase.Repo
alias OrangeBase.Tenants.Tenant

alias OrangeBase.Accounts.{
  User,
  Role,
  Permission,
  RolePermission,
  UserRole
}

now = DateTime.utc_now() |> DateTime.truncate(:second)

# ------------------------------------------------------------------
# Tenant
# ------------------------------------------------------------------

school1 =
  case Repo.get_by(Tenant, [schema_name: "school_1"], prefix: "public") do
    nil ->
      Repo.insert!(
        %Tenant{
          name: "School 1",
          schema_name: "school_1",
          status: "active"
        },
        prefix: "public"
      )

    tenant ->
      tenant
  end

# ------------------------------------------------------------------
# Users
# ------------------------------------------------------------------

create_user = fn email, password, tenant ->
  hashed_password = Bcrypt.hash_pwd_salt(password)

  case Accounts.get_user_by_email(email) do
    nil ->
      Repo.insert!(
        %User{
          email: email,
          hashed_password: hashed_password,
          confirmed_at: now,
          tenant_id: tenant.id
        },
        prefix: "public"
      )

    user ->
      user
      |> Ecto.Changeset.change(%{
        hashed_password: hashed_password,
        confirmed_at: user.confirmed_at || now,
        tenant_id: tenant.id
      })
      |> Repo.update!(prefix: "public")
  end
end

# ------------------------------------------------------------------
# Roles
# ------------------------------------------------------------------

create_role = fn name, code ->
  case Repo.get_by(Role, [code: code], prefix: "public") do
    nil ->
      Repo.insert!(
        %Role{
          name: name,
          code: code
        },
        prefix: "public"
      )

    role ->
      role
  end
end

# ------------------------------------------------------------------
# Permissions
# ------------------------------------------------------------------

create_permission = fn name, code, module_name ->
  case Repo.get_by(Permission, [code: code], prefix: "public") do
    nil ->
      Repo.insert!(
        %Permission{
          name: name,
          code: code,
          module: module_name
        },
        prefix: "public"
      )

    permission ->
      permission
  end
end

# ------------------------------------------------------------------
# Role Permissions
# ------------------------------------------------------------------

assign_permission_to_role = fn role, permission ->
  unless Repo.get_by(
           RolePermission,
           [role_id: role.id, permission_id: permission.id],
           prefix: "public"
         ) do
    Repo.insert!(
      %RolePermission{
        role_id: role.id,
        permission_id: permission.id
      },
      prefix: "public"
    )
  end
end

# ------------------------------------------------------------------
# User Roles
# ------------------------------------------------------------------

assign_role_to_user = fn user, role ->
  unless Repo.get_by(
           UserRole,
           [user_id: user.id, role_id: role.id],
           prefix: "public"
         ) do
    Repo.insert!(
      %UserRole{
        user_id: user.id,
        role_id: role.id
      },
      prefix: "public"
    )
  end
end

# ------------------------------------------------------------------
# Roles
# ------------------------------------------------------------------

system_admin_role =
  create_role.(
    "System Admin",
    "system_admin"
  )

viewer_role =
  create_role.(
    "Notices Viewer",
    "notices_viewer"
  )

manager_role =
  create_role.(
    "Notices Manager",
    "notices_manager"
  )

# ------------------------------------------------------------------
# Permissions
# ------------------------------------------------------------------

notice_permissions = [
  create_permission.(
    "View Notices",
    "notices.read",
    "notices"
  ),
  create_permission.(
    "Create Notices",
    "notices.create",
    "notices"
  ),
  create_permission.(
    "Update Notices",
    "notices.update",
    "notices"
  ),
  create_permission.(
    "Delete Notices",
    "notices.delete",
    "notices"
  ),
  create_permission.(
    "Restore Notices",
    "notices.restore",
    "notices"
  )
]

read_permission =
  Repo.get_by!(
    Permission,
    [code: "notices.read"],
    prefix: "public"
  )

assign_permission_to_role.(viewer_role, read_permission)

Enum.each(notice_permissions, fn permission ->
  assign_permission_to_role.(manager_role, permission)
end)

Repo.all(Permission, prefix: "public")
|> Enum.each(fn permission ->
  assign_permission_to_role.(system_admin_role, permission)
end)

# ------------------------------------------------------------------
# Users
# ------------------------------------------------------------------

manager_user =
  create_user.(
    "notice.manager@example.com",
    "password123456",
    school1
  )

viewer_user =
  create_user.(
    "notice.viewer@example.com",
    "password123456",
    school1
  )

admin_user =
  create_user.(
    "admin@example.com",
    "password123456",
    school1
  )

# ------------------------------------------------------------------
# Assign Roles
# ------------------------------------------------------------------

assign_role_to_user.(manager_user, manager_role)
assign_role_to_user.(viewer_user, viewer_role)
assign_role_to_user.(admin_user, system_admin_role)

# ------------------------------------------------------------------
# Output
# ------------------------------------------------------------------

IO.puts("")
IO.puts("Seed completed successfully.")
IO.puts("Tenant: #{school1.name}")
IO.puts("Schema: #{school1.schema_name}")
IO.puts("")
IO.puts("Admin:   admin@example.com / password123456")
IO.puts("Manager: notice.manager@example.com / password123456")
IO.puts("Viewer:  notice.viewer@example.com / password123456")