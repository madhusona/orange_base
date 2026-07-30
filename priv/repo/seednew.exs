import Ecto.Query

alias OrangeBase.Repo
alias OrangeBase.Tenants.Tenant

alias OrangeBase.Accounts.{
  User,
  Role,
  UserRole
}

now =
  DateTime.utc_now()
  |> DateTime.truncate(:second)

# ------------------------------------------------------------------
# Tenant
# ------------------------------------------------------------------

school1 =
  case Repo.get_by(
         Tenant,
         [schema_name: "school_1"],
         prefix: "public"
       ) do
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
# Super Admin Role
# ------------------------------------------------------------------

super_admin_role =
  case Repo.get_by(
         Role,
         [code: "super_admin"],
         prefix: "public"
       ) do
    nil ->
      Repo.insert!(
        %Role{
          name: "Super Admin",
          code: "super_admin"
        },
        prefix: "public"
      )

    role ->
      role
  end

# ------------------------------------------------------------------
# Admin User
# ------------------------------------------------------------------

admin_email = "admin@lakgiri.in"
admin_password = "password123456"

hashed_password =
  Bcrypt.hash_pwd_salt(admin_password)

admin_user =
  case Repo.get_by(
         User,
         [email: admin_email],
         prefix: "public"
       ) do
    nil ->
      Repo.insert!(
        %User{
          email: admin_email,
          hashed_password: hashed_password,
          confirmed_at: now,
          tenant_id: school1.id
        },
        prefix: "public"
      )

    user ->
      user
      |> Ecto.Changeset.change(%{
        hashed_password: hashed_password,
        confirmed_at: user.confirmed_at || now,
        tenant_id: school1.id
      })
      |> Repo.update!(prefix: "public")
  end

# ------------------------------------------------------------------
# Ensure Admin Has Only Super Admin Role
# ------------------------------------------------------------------

Repo.delete_all(
  from(ur in UserRole,
    where: ur.user_id == ^admin_user.id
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

# ------------------------------------------------------------------
# Output
# ------------------------------------------------------------------

IO.puts("")
IO.puts("Seed completed successfully.")
IO.puts("Tenant: #{school1.name}")
IO.puts("Schema: #{school1.schema_name}")
IO.puts("Role: #{super_admin_role.name}")
IO.puts("")
IO.puts("Admin: #{admin_email} / #{admin_password}")