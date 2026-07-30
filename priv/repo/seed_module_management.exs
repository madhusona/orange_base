alias OrangeBase.Repo

alias OrangeBase.Accounts.{
  Permission,
  Role,
  RolePermission
}

now =
  DateTime.utc_now()
  |> DateTime.truncate(:second)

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
         [
           role_id: role.id,
           permission_id: permission.id
         ],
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

module_permissions = [
  get_or_create_permission.(
    "View Modules",
    "modules.read",
    "modules"
  ),
  get_or_create_permission.(
    "Manage Modules",
    "modules.manage",
    "modules"
  )
]

super_admin =
  get_or_create_role.(
    "System Admin",
    "super_admin"
  )

Enum.each(module_permissions, fn permission ->
  grant.(super_admin, permission)
end)

IO.puts("")
IO.puts("Module management seed completed.")
IO.puts("")
IO.puts("Permissions:")
IO.puts("  modules.read")
IO.puts("  modules.manage")
IO.puts("")
IO.puts("Role granted:")
IO.puts("  System Admin (super_admin)")
IO.puts("")
IO.puts("No other role received module-management permissions.")