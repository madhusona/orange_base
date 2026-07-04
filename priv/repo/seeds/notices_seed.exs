alias OrangeBase.Repo
alias OrangeBase.Accounts.{Role, Permission, RolePermission}
alias OrangeBase.Modules.Module

get_or_insert = fn schema, lookup, attrs ->
  Repo.get_by(schema, lookup) || Repo.insert!(struct(schema, attrs))
end

module =
  get_or_insert.(Module, [code: "notices"], %{
    name: "Notice Board",
    code: "notices",
    enabled: true
  })

viewer =
  get_or_insert.(Role, [code: "notices_viewer"], %{
    name: "Notices Viewer",
    code: "notices_viewer"
  })

manager =
  get_or_insert.(Role, [code: "notices_manager"], %{
    name: "Notices Manager",
    code: "notices_manager"
  })

permission_defs = [
  {"View Notices", "notices.read"},
  {"Create Notices", "notices.create"},
  {"Update Notices", "notices.update"},
  {"Delete Notices", "notices.delete"},
  {"Restore Notices", "notices.restore"}
]

permissions =
  Enum.map(permission_defs, fn {name, code} ->
    get_or_insert.(Permission, [code: code], %{
      name: name,
      code: code,
      module: module.code
    })
  end)

insert_role_permission = fn role, permission ->
  Repo.get_by(RolePermission, role_id: role.id, permission_id: permission.id) ||
    Repo.insert!(%RolePermission{role_id: role.id, permission_id: permission.id})
end

read_permission = Enum.find(permissions, &(&1.code == "notices.read"))
insert_role_permission.(viewer, read_permission)
Enum.each(permissions, &insert_role_permission.(manager, &1))

IO.puts("Notice Board module, roles and permissions seeded successfully.")
