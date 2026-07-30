import Ecto.Query

alias OrangeBase.{Repo, Modules, Tenancy}
alias OrangeBase.Accounts.{Permission, Role, RolePermission, User}
alias OrangeBase.LanguageCoach
alias OrangeBase.Tenants.Tenant

actor_email = "admin@lakgiri.in"
now = DateTime.utc_now() |> DateTime.truncate(:second)
original_tenant = Repo.current_tenant()

# Shared OrangeBase tables are stored in the public schema.
Repo.put_tenant(nil)

try do
  actor =
    Repo.get_by!(
      User,
      [email: actor_email],
      prefix: "public"
    )

  # ---------------------------------------------------------------------------
  # Create or retrieve the Language Coach module
  # ---------------------------------------------------------------------------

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

  # ---------------------------------------------------------------------------
  # Permissions
  # ---------------------------------------------------------------------------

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
        Repo.get_by(
          Permission,
          [code: code],
          prefix: "public"
        ) ||
          Repo.insert!(
            %Permission{
              code: code,
              name:
                code
                |> String.replace("language_coach.", "")
                |> String.replace("_", " ")
                |> String.split()
                |> Enum.map_join(" ", &String.capitalize/1),
              module: "language_coach",
              user_id: actor.id,
              inserted_at: now,
              updated_at: now
            },
            prefix: "public"
          )

      {code, permission}
    end)

  # ---------------------------------------------------------------------------
  # Role helpers
  # ---------------------------------------------------------------------------

  get_or_create_role = fn name, code ->
    Repo.get_by(
      Role,
      [code: code],
      prefix: "public"
    ) ||
      Repo.insert!(
        %Role{
          code: code,
          name: name,
          user_id: actor.id,
          inserted_at: now,
          updated_at: now
        },
        prefix: "public"
      )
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

  # ---------------------------------------------------------------------------
  # Create roles
  # ---------------------------------------------------------------------------

  language_learner =
    get_or_create_role.(
      "Language Learner",
      "language_learner"
    )

  language_teacher =
    get_or_create_role.(
      "Language Teacher",
      "language_teacher"
    )

  language_coach_admin =
    get_or_create_role.(
      "Language Coach Admin",
      "language_coach_admin"
    )

  super_admin =
    get_or_create_role.(
      "System Admin",
      "super_admin"
    )

  # ---------------------------------------------------------------------------
  # Assign permissions to roles
  # ---------------------------------------------------------------------------

  grant_permissions.(
    language_learner,
    [
      "language_coach.practice",
      "language_coach.view_progress"
    ]
  )

  grant_permissions.(
    language_teacher,
    [
      "language_coach.practice",
      "language_coach.manage_learners",
      "language_coach.view_progress"
    ]
  )

  grant_permissions.(
    language_coach_admin,
    permission_codes
  )

  # Super Admin receives every Language Coach permission.
  grant_permissions.(
    super_admin,
    permission_codes
  )

  # ---------------------------------------------------------------------------
  # Check that the Language Coach tenant migration exists
  # ---------------------------------------------------------------------------

  migration_dir =
    Application.app_dir(
      :orange_base,
      "priv/repo/tenant_migrations"
    )

  language_coach_migration_present? =
    migration_dir
    |> Path.join("*.exs")
    |> Path.wildcard()
    |> Enum.any?(fn file ->
      case File.read(file) do
        {:ok, contents} ->
          String.contains?(
            contents,
            "language_coach_settings"
          )

        {:error, _reason} ->
          false
      end
    end)

  unless language_coach_migration_present? do
    raise """
    Language Coach tenant migration was not found in #{migration_dir}.

    Copy the Language Coach migration file into:

      priv/repo/tenant_migrations/

    Then run:

      MIX_ENV=prod mix compile

    After compilation, execute this seed again.
    """
  end

  # ---------------------------------------------------------------------------
  # Apply tenant migrations
  # ---------------------------------------------------------------------------

  IO.puts(
    "Applying pending tenant migrations before seeding Language Coach..."
  )

  Tenancy.migrate_all()

  # ---------------------------------------------------------------------------
  # Seed Language Coach settings and programme for every tenant
  # ---------------------------------------------------------------------------

  tenants =
    Repo.all(
      Tenant,
      prefix: "public"
    )

  Enum.each(tenants, fn tenant ->
    previous_tenant = Repo.current_tenant()

    Repo.put_tenant(tenant.schema_name)

    try do
      case LanguageCoach.get_or_create_settings(actor) do
        {:ok, _settings} ->
          :ok

        {:error, reason} ->
          raise """
          Language Coach settings seed failed for #{tenant.schema_name}:

          #{inspect(reason)}
          """

        _settings ->
          :ok
      end

      case LanguageCoach.seed_default_programme() do
        {:ok, _programme} ->
          :ok

        {:error, reason} ->
          raise """
          Language Coach programme seed failed for #{tenant.schema_name}:

          #{inspect(reason)}
          """

        _programme ->
          :ok
      end

      IO.puts(
        "Seeded Language Coach tenant data for #{tenant.schema_name}"
      )
    after
      Repo.put_tenant(previous_tenant)
    end
  end)

  IO.puts("")
  IO.puts("Language Coach seeded successfully.")
  IO.puts("Module ID: #{module.id}")
  IO.puts("")
  IO.puts("Roles configured:")
  IO.puts("  language_learner")
  IO.puts("  language_teacher")
  IO.puts("  language_coach_admin")
  IO.puts("  super_admin")
  IO.puts("")
  IO.puts("All Language Coach permissions granted to super_admin.")
after
  Repo.put_tenant(original_tenant)
end