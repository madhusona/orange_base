

import Ecto.Query

alias OrangeBase.Repo

alias OrangeBase.Accounts.{
  Permission,
  Role,
  RolePermission,
  User
}

alias OrangeBase.Modules.Module, as: AppModule

now =
  DateTime.utc_now()
  |> DateTime.truncate(:second)

original_tenant = Repo.current_tenant()

# Shared users, roles, permissions, and modules are stored in public.
Repo.put_tenant(nil)

try do
  # ----------------------------------------------------------------
  # Seed actor
  # ----------------------------------------------------------------

  actor_email =
    System.get_env(
      "ORANGE_BASE_SEED_ACTOR",
      "admin@lakgiri.in"
    )

  actor =
    Repo.get_by!(
      User,
      [email: actor_email],
      prefix: "public"
    )

  # ----------------------------------------------------------------
  # Create or enable Vehicle Tracker module
  # ----------------------------------------------------------------

  app_module =
    case Repo.get_by(
           AppModule,
           [code: "vehicle_tracker"],
           prefix: "public"
         ) do
      nil ->
        Repo.insert!(
          %AppModule{
            name: "Vehicle Tracker",
            code: "vehicle_tracker",
            enabled: true,
            user_id: actor.id
          },
          prefix: "public"
        )

      existing_module ->
        existing_module
        |> Ecto.Changeset.change(%{
          name: "Vehicle Tracker",
          enabled: true,
          user_id: existing_module.user_id || actor.id
        })
        |> Repo.update!(prefix: "public")
    end

  # ----------------------------------------------------------------
  # Permission definitions
  # ----------------------------------------------------------------

  permission_definitions = [
    {"View Vehicles", "vehicle_tracker.read"},
    {"Create Vehicles", "vehicle_tracker.create"},
    {"Update Vehicles", "vehicle_tracker.update"},
    {"Delete Vehicles", "vehicle_tracker.delete"},
    {"Restore Vehicles", "vehicle_tracker.restore"},
    {"Manage Vehicle Types", "vehicle_tracker.manage_types"},
    {"Assign People", "vehicle_tracker.assign_people"},
    {"Manage Tracking Devices", "vehicle_tracker.manage_devices"},
    {"Manage Vehicle Documents", "vehicle_tracker.manage_documents"},
    {"Manage Trips", "vehicle_tracker.manage_trips"},
    {"View Vehicle Tracking", "vehicle_tracker.view_tracking"},
    {"Share Vehicle Tracking", "vehicle_tracker.share_tracking"}
  ]

  permission_codes =
    Enum.map(
      permission_definitions,
      fn {_name, code} -> code end
    )

  permissions =
    Map.new(permission_definitions, fn {name, code} ->
      permission =
        case Repo.get_by(
               Permission,
               [code: code],
               prefix: "public"
             ) do
          nil ->
            Repo.insert!(
              %Permission{
                name: name,
                code: code,
                module: "vehicle_tracker",
                user_id: actor.id,
                inserted_at: now,
                updated_at: now
              },
              prefix: "public"
            )

          existing_permission ->
            existing_permission
            |> Ecto.Changeset.change(%{
              name: name,
              module: "vehicle_tracker",
              user_id: existing_permission.user_id || actor.id
            })
            |> Repo.update!(prefix: "public")
        end

      {code, permission}
    end)

  # ----------------------------------------------------------------
  # Role helpers
  # ----------------------------------------------------------------

  get_or_create_role = fn name, code ->
    case Repo.get_by(
           Role,
           [code: code],
           prefix: "public"
         ) do
      nil ->
        Repo.insert!(
          %Role{
            name: name,
            code: code,
            user_id: actor.id,
            inserted_at: now,
            updated_at: now
          },
          prefix: "public"
        )

      existing_role ->
        existing_role
        |> Ecto.Changeset.change(%{
          name: name,
          user_id: existing_role.user_id || actor.id
        })
        |> Repo.update!(prefix: "public")
    end
  end

  grant_permissions = fn role, codes ->
    Enum.each(codes, fn code ->
      permission = Map.fetch!(permissions, code)

      role_permission_query =
        from role_permission in RolePermission,
          where:
            role_permission.role_id == ^role.id and
              role_permission.permission_id == ^permission.id

      unless Repo.exists?(
               role_permission_query,
               prefix: "public"
             ) do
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
  end

  # ----------------------------------------------------------------
  # Create roles
  # ----------------------------------------------------------------

  fleet_admin =
    get_or_create_role.(
      "Fleet Admin",
      "fleet_admin"
    )

  vehicle_operator =
    get_or_create_role.(
      "Vehicle Operator",
      "vehicle_operator"
    )

  vehicle_viewer =
    get_or_create_role.(
      "Vehicle Viewer",
      "vehicle_viewer"
    )

  super_admin =
    get_or_create_role.(
      "Super Admin",
      "super_admin"
    )

  # ----------------------------------------------------------------
  # Assign permissions
  # ----------------------------------------------------------------

  # Full Vehicle Tracker administration.
  grant_permissions.(
    fleet_admin,
    permission_codes
  )

  # Trip operation and tracking access.
  grant_permissions.(
    vehicle_operator,
    [
      "vehicle_tracker.read",
      "vehicle_tracker.manage_trips",
      "vehicle_tracker.view_tracking"
    ]
  )

  # Read-only vehicle and tracking access.
  grant_permissions.(
    vehicle_viewer,
    [
      "vehicle_tracker.read",
      "vehicle_tracker.view_tracking"
    ]
  )

  # Super Admin receives every Vehicle Tracker permission.
  grant_permissions.(
    super_admin,
    permission_codes
  )

  # ----------------------------------------------------------------
  # Output
  # ----------------------------------------------------------------

  IO.puts("")
  IO.puts("Vehicle Tracker seed completed successfully.")
  IO.puts("")
  IO.puts("Module:")
  IO.puts("  #{app_module.name} (#{app_module.code})")
  IO.puts("  Enabled: #{app_module.enabled}")
  IO.puts("")
  IO.puts("Permissions created or confirmed:")

  Enum.each(permission_codes, fn code ->
    IO.puts("  #{code}")
  end)

  IO.puts("")
  IO.puts("Roles configured:")
  IO.puts("  fleet_admin")
  IO.puts("  vehicle_operator")
  IO.puts("  vehicle_viewer")
  IO.puts("  super_admin")
  IO.puts("")
  IO.puts(
    "All Vehicle Tracker permissions were granted to fleet_admin and super_admin."
  )
after
  Repo.put_tenant(original_tenant)
end

