import Ecto.Query

alias OrangeBase.{Repo, Tenancy, Tenants}

alias OrangeBase.Accounts.{
  Role,
  User,
  UserRole
}

alias OrangeBase.Tenants.Tenant

now =
  DateTime.utc_now()
  |> DateTime.truncate(:second)

original_tenant = Repo.current_tenant()

# ------------------------------------------------------------------
# Configuration
# ------------------------------------------------------------------

tenant_name =
  System.get_env("ORANGE_BASE_TENANT_NAME", "School 1")

tenant_schema =
  System.get_env("ORANGE_BASE_TENANT_SCHEMA", "school_1")

admin_email =
  System.get_env("ORANGE_BASE_ADMIN_EMAIL", "admin@lakgiri.in")

# Required when creating the administrator for the first time.
# When the user already exists, omit this variable to preserve the
# current password.
admin_password =
  System.get_env("ORANGE_BASE_ADMIN_PASSWORD")

# Shared OrangeBase tables live in the public schema.
Repo.put_tenant(nil)

try do
  # ----------------------------------------------------------------
  # Create or repair tenant
  # ----------------------------------------------------------------

  school1 =
    case Repo.get_by(
           Tenant,
           [schema_name: tenant_schema],
           prefix: "public"
         ) do
      nil ->
        IO.puts(
          "Creating tenant record and schema: #{tenant_schema}"
        )

        case Tenants.create_tenant(%{
               "name" => tenant_name,
               "schema_name" => tenant_schema,
               "status" => "active"
             }) do
          {:ok, tenant} ->
            tenant

          {:error, changeset} ->
            raise """
            Tenant creation failed:

            #{inspect(changeset.errors, pretty: true)}
            """
        end

      existing_tenant ->
        IO.puts(
          "Tenant record already exists: #{existing_tenant.schema_name}"
        )

        # Ensure the existing tenant is active and has the intended name.
        existing_tenant =
          existing_tenant
          |> Tenant.changeset(%{
            "name" => tenant_name,
            "status" => "active"
          })
          |> Repo.update!(prefix: "public")

        # Important:
        # This creates the schema when it is missing and applies all
        # pending tenant migrations when it already exists.
        IO.puts(
          "Creating or migrating tenant schema: " <>
            existing_tenant.schema_name
        )

        Tenancy.create_schema(existing_tenant.schema_name)

        existing_tenant
    end

  # ----------------------------------------------------------------
  # Create or update administrator
  # ----------------------------------------------------------------

  base_admin_attrs = %{
    "email" => admin_email,
    "name" => "Super Administrator",
    "status" => "active",
    "tenant_id" => school1.id
  }

  admin_user =
    case Repo.get_by(
           User,
           [email: admin_email],
           prefix: "public"
         ) do
      nil ->
        password =
          case admin_password do
            password
            when is_binary(password) and
                   byte_size(password) >= 12 ->
              password

            _ ->
              raise """
              ORANGE_BASE_ADMIN_PASSWORD is required when creating the
              administrator for the first time.

              The password must contain at least 12 characters.
              """
          end

        attrs =
          Map.put(
            base_admin_attrs,
            "password",
            password
          )

        %User{}
        |> User.management_changeset(attrs)
        |> Ecto.Changeset.put_change(:confirmed_at, now)
        |> Repo.insert!(prefix: "public")

      existing_user ->
        # Preserve the current password unless
        # ORANGE_BASE_ADMIN_PASSWORD is explicitly provided.
        attrs =
          if is_binary(admin_password) and
               admin_password != "" do
            Map.put(
              base_admin_attrs,
              "password",
              admin_password
            )
          else
            base_admin_attrs
          end

        existing_user
        |> User.management_changeset(attrs)
        |> Ecto.Changeset.put_change(
          :confirmed_at,
          existing_user.confirmed_at || now
        )
        |> Repo.update!(prefix: "public")
    end

  # ----------------------------------------------------------------
  # Create or update Super Admin role
  # ----------------------------------------------------------------

  super_admin_role =
    case Repo.get_by(
           Role,
           [code: "super_admin"],
           prefix: "public"
         ) do
      nil ->
        %Role{}
        |> Role.changeset(
          %{
            "name" => "Super Admin",
            "code" => "super_admin"
          },
          %{user: admin_user}
        )
        |> Repo.insert!(prefix: "public")

      existing_role ->
        existing_role
        |> Role.changeset(
          %{
            "name" => "Super Admin",
            "code" => "super_admin"
          },
          %{user: admin_user}
        )
        |> Repo.update!(prefix: "public")
    end

  # ----------------------------------------------------------------
  # Ensure administrator has only the Super Admin role
  # ----------------------------------------------------------------

  Repo.delete_all(
    from(
      user_role in UserRole,
      where: user_role.user_id == ^admin_user.id
    ),
    prefix: "public"
  )

  Repo.insert!(
    %UserRole{
      user_id: admin_user.id,
      role_id: super_admin_role.id
    },
    prefix: "public"
  )

  # ----------------------------------------------------------------
  # Output
  # ----------------------------------------------------------------

  IO.puts("")
  IO.puts("Seed completed successfully.")
  IO.puts("")
  IO.puts("Tenant ID: #{school1.id}")
  IO.puts("Tenant: #{school1.name}")
  IO.puts("Schema: #{school1.schema_name}")
  IO.puts("Status: #{school1.status}")
  IO.puts("")
  IO.puts("Role: #{super_admin_role.name}")
  IO.puts("Role code: #{super_admin_role.code}")
  IO.puts("")
  IO.puts("Administrator: #{admin_user.email}")
  IO.puts("")
  IO.puts(
    "The administrator password was not printed for security."
  )
after
  Repo.put_tenant(original_tenant)
end