import Ecto.Query

alias OrangeBase.{Repo, Modules, Tenancy}
alias OrangeBase.Accounts.{Permission, Role, RolePermission, User}
alias OrangeBase.LanguageCoach
alias OrangeBase.Tenants.Tenant

actor_email = System.fetch_env!("ORANGE_BASE_SEED_ACTOR")
now = DateTime.utc_now() |> DateTime.truncate(:second)
original_tenant = Repo.current_tenant()

# Shared OrangeBase tables live in the public schema.
Repo.put_tenant(nil)

try do
  actor = Repo.get_by!(User, [email: actor_email], prefix: "public")

  module =
    case Modules.get_module_by_code("language_coach") do
      nil ->
        {:ok, created_module} =
          Modules.create_module(
            %{
              "code" => "language_coach",
              "name" => "Language Coach",
              "enabled" => true
            },
            actor
          )

        created_module

      existing_module ->
        existing_module
    end

  permission_codes = [
    "language_coach.practice",
    "language_coach.manage_learners",
    "language_coach.view_progress",
    "language_coach.manage_programmes",
    "language_coach.manage_settings"
  ]

  permissions =
    Map.new(permission_codes, fn code ->
      permission =
        Repo.get_by(Permission, [code: code], prefix: "public") ||
          Repo.insert!(
            %Permission{
              code: code,
              name:
                code
                |> String.replace("language_coach.", "")
                |> String.replace("_", " ")
                |> String.capitalize(),
              module: "language_coach",
              user_id: actor.id,
              inserted_at: now,
              updated_at: now
            },
            prefix: "public"
          )

      {code, permission}
    end)

  role_permissions = %{
    "language_learner" => [
      "language_coach.practice",
      "language_coach.view_progress"
    ],
    "language_teacher" => [
      "language_coach.practice",
      "language_coach.manage_learners",
      "language_coach.view_progress"
    ],
    "language_coach_admin" => permission_codes
  }

  Enum.each(role_permissions, fn {role_code, codes} ->
    role =
      Repo.get_by(Role, [code: role_code], prefix: "public") ||
        Repo.insert!(
          %Role{
            code: role_code,
            name:
              role_code
              |> String.replace("_", " ")
              |> String.split()
              |> Enum.map_join(" ", &String.capitalize/1),
            user_id: actor.id,
            inserted_at: now,
            updated_at: now
          },
          prefix: "public"
        )

    Enum.each(codes, fn code ->
      permission = Map.fetch!(permissions, code)

      role_permission_query =
        from rp in RolePermission,
          where:
            rp.role_id == ^role.id and
              rp.permission_id == ^permission.id

      unless Repo.exists?(role_permission_query, prefix: "public") do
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

  # Tenant-scoped Language Coach tables must exist before tenant data is seeded.
  migration_dir = Application.app_dir(:orange_base, "priv/repo/tenant_migrations")

  language_coach_migration_present? =
    migration_dir
    |> Path.join("*.exs")
    |> Path.wildcard()
    |> Enum.any?(fn file ->
      case File.read(file) do
        {:ok, contents} -> String.contains?(contents, "language_coach_settings")
        {:error, _reason} -> false
      end
    end)

  unless language_coach_migration_present? do
    raise """
    Language Coach tenant migration was not found in #{migration_dir}.

    Copy the module's priv/repo/tenant_migrations/*.exs file into the OrangeBase
    project, run mix compile, and execute this seed again.
    """
  end

  IO.puts("Applying pending tenant migrations before seeding Language Coach...")
  Tenancy.migrate_all()

  tenants = Repo.all(Tenant, prefix: "public")

  Enum.each(tenants, fn tenant ->
    previous_tenant = Repo.current_tenant()
    Repo.put_tenant(tenant.schema_name)

    try do
      case LanguageCoach.get_or_create_settings(actor) do
        {:ok, _settings} ->
          :ok

        {:error, reason} ->
          raise "Settings seed failed for #{tenant.schema_name}: #{inspect(reason)}"

        _settings ->
          :ok
      end

      case LanguageCoach.seed_default_programme() do
        {:ok, _programme} ->
          :ok

        {:error, reason} ->
          raise "Programme seed failed for #{tenant.schema_name}: #{inspect(reason)}"

        _programme ->
          :ok
      end

      IO.puts("Seeded Language Coach tenant data for #{tenant.schema_name}")
    after
      Repo.put_tenant(previous_tenant)
    end
  end)

  IO.puts("Language Coach seeded successfully. Module id=#{module.id}")
after
  Repo.put_tenant(original_tenant)
end
