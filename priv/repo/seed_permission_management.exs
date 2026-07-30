alias OrangeBase.Repo

alias OrangeBase.Accounts.{
  Permission,
  Role,
  RolePermission
}

now = DateTime.utc_now() |> DateTime.truncate(:second)

get_or_create_permission = fn name, code, module_name ->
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

get_or_create_role = fn name, code ->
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

grant = fn role, permission ->
  case Repo.get_by(
         RolePermission,
         [role_id: role.id, permission_id: permission.id],
         prefix: "public"
       ) do
    nil ->
      Repo.insert_all(
        RolePermission,
        [
          %{
            role_id: role.id,
            permission_id: permission.id,
            inserted_at: now,
            updated_at: now
          }
        ],
        prefix: "public"
      )

    _existing ->
      :ok
  end
end

management_permissions = [
  get_or_create_permission.("View Users", "users.read", "users"),
  get_or_create_permission.("View Roles", "roles.read", "roles"),
  get_or_create_permission.("Manage Roles", "roles.write", "roles"),
  get_or_create_permission.("View Permissions", "permissions.read", "permissions"),
  get_or_create_permission.("Manage Permissions", "permissions.write", "permissions")
]

system_admin = get_or_create_role.("System Admin", "system_admin")
permission_manager = get_or_create_role.("Permission Manager", "permission_manager")

Enum.each(management_permissions, fn permission ->
  grant.(system_admin, permission)
  grant.(permission_manager, permission)
end)

IO.puts("")
IO.puts("Permission management seed completed.")
IO.puts("Role available: Permission Manager (permission_manager)")
IO.puts("Assign permission_manager to a user through Swagger or the Roles API.")
