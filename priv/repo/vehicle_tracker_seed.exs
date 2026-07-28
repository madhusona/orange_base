# Run after the normal OrangeBase public seeds.
# Example:
# ORANGE_BASE_SEED_ACTOR=admin@example.com mix run priv/repo/vehicle_tracker_seed.exs

import Ecto.Query

alias OrangeBase.Repo
alias OrangeBase.Accounts.{Permission, Role, RolePermission, User}
alias OrangeBase.Modules.Module, as: AppModule

Repo.put_tenant(nil)

actor_email = System.get_env("ORANGE_BASE_SEED_ACTOR") || "admin@example.com"
actor = Repo.get_by!(User, [email: actor_email], prefix: "public")
now = DateTime.utc_now(:second)

app_module =
  Repo.get_by(AppModule, [code: "vehicle_tracker"], prefix: "public") ||
    Repo.insert!(
      %AppModule{
        name: "Vehicle Tracker",
        code: "vehicle_tracker",
        enabled: true,
        user_id: actor.id
      },
      prefix: "public"
    )

permission_codes = [
  "vehicle_tracker.read",
  "vehicle_tracker.create",
  "vehicle_tracker.update",
  "vehicle_tracker.delete",
  "vehicle_tracker.restore",
  "vehicle_tracker.manage_types",
  "vehicle_tracker.assign_people",
  "vehicle_tracker.manage_devices",
  "vehicle_tracker.manage_documents",
  "vehicle_tracker.manage_trips",
  "vehicle_tracker.view_tracking",
  "vehicle_tracker.share_tracking"
]

permissions =
  Map.new(permission_codes, fn code ->
    permission =
      Repo.get_by(Permission, [code: code], prefix: "public") ||
        Repo.insert!(
          %Permission{
            name: code,
            code: code,
            module: "vehicle_tracker",
            user_id: actor.id
          },
          prefix: "public"
        )

    {code, permission}
  end)

roles = %{
  "fleet_admin" => permission_codes,
  "vehicle_operator" => [
    "vehicle_tracker.read",
    "vehicle_tracker.manage_trips",
    "vehicle_tracker.view_tracking"
  ],
  "vehicle_viewer" => [
    "vehicle_tracker.read",
    "vehicle_tracker.view_tracking"
  ]
}

Enum.each(roles, fn {role_code, codes} ->
  role_name = role_code |> String.replace("_", " ") |> String.split() |> Enum.map_join(" ", &String.capitalize/1)

  role =
    Repo.get_by(Role, [code: role_code], prefix: "public") ||
      Repo.insert!(
        %Role{name: role_name, code: role_code, user_id: actor.id},
        prefix: "public"
      )

  Enum.each(codes, fn code ->
    permission = Map.fetch!(permissions, code)

    role_permission_query =
      from rp in RolePermission,
        where: rp.role_id == ^role.id and rp.permission_id == ^permission.id

    exists? = Repo.exists?(role_permission_query, prefix: "public")

    unless exists? do
      Repo.insert!(
        %RolePermission{
          role_id: role.id,
          permission_id: permission.id,
          user_id: actor.id,
          inserted_at: now,
          updated_at: now
        },
        prefix: "public"
      )
    end
  end)
end)

IO.inspect(%{
  module: app_module.code,
  permissions: permission_codes,
  roles: Map.keys(roles)
})
