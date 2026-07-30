alias OrangeBase.Repo

alias OrangeBase.Accounts.{
  Permission,
  Role,
  RolePermission
}

create_permission = fn name, code ->
  case Repo.get_by(Permission, [code: code], prefix: "public") do
    nil ->
      Repo.insert!(
        %Permission{
          name: name,
          code: code,
          module: "tenants"
        },
        prefix: "public"
      )

    permission ->
      permission
  end
end

create_role = fn name, code ->
  case Repo.get_by(Role, [code: code], prefix: "public") do
    nil ->
      Repo.insert!(%Role{name: name, code: code}, prefix: "public")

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
      Repo.insert!(
        %RolePermission{
          role_id: role.id,
          permission_id: permission.id
        },
        prefix: "public"
      )

    _existing ->
      :ok
  end
end

read_permission = create_permission.("View Tenants", "tenants.read")
create_permission_record = create_permission.("Create Tenants", "tenants.create")
delete_permission = create_permission.("Delete Tenants", "tenants.delete")

all_permissions = [
  read_permission,
  create_permission_record,
  delete_permission
]

system_admin = create_role.("System Admin", "system_admin")
tenant_viewer = create_role.("Tenant Viewer", "tenant_viewer")
tenant_manager = create_role.("Tenant Manager", "tenant_manager")
tenant_admin = create_role.("Tenant Administrator", "tenant_admin")

grant.(tenant_viewer, read_permission)

Enum.each([read_permission, create_permission_record], fn permission ->
  grant.(tenant_manager, permission)
end)

Enum.each(all_permissions, fn permission ->
  grant.(tenant_admin, permission)
  grant.(system_admin, permission)
end)

IO.puts("")
IO.puts("Tenant-management permissions and roles are ready.")
IO.puts("")
IO.puts("Permissions:")
IO.puts("  tenants.read")
IO.puts("  tenants.create")
IO.puts("  tenants.delete")
IO.puts("")
IO.puts("Roles:")
IO.puts("  tenant_viewer  -> list and view")
IO.puts("  tenant_manager -> list, view, and create")
IO.puts("  tenant_admin   -> list, view, create, and permanently delete")
IO.puts("")
IO.puts("No role was assigned to a user automatically.")
