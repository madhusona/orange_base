defmodule OrangeBase.Tenancy do
  @moduledoc "Create, migrate, and drop per-tenant Postgres schemas."

  alias OrangeBase.Repo
  alias OrangeBase.Tenants.Tenant

  @valid ~r/^[a-z][a-z0-9_]{1,48}$/

  def create_schema(schema) when is_binary(schema) do
    true = Regex.match?(@valid, schema)        # injection guard
    Repo.query!(~s(CREATE SCHEMA IF NOT EXISTS "#{schema}"))
    migrate(schema)
  end

  def migrate(schema) do
    Ecto.Migrator.run(Repo, [path()], :up, all: true, prefix: schema)
  end

  def drop_schema(schema) when is_binary(schema) do
    true = Regex.match?(@valid, schema)
    Repo.query!(~s(DROP SCHEMA IF EXISTS "#{schema}" CASCADE))
  end

  @doc "Apply pending tenant migrations to every tenant (run after deploys)."
  def migrate_all do
    Tenant
    |> Repo.all(prefix: "public")
    |> Enum.each(fn t -> migrate(t.schema_name) end)
  end

  defp path, do: Application.app_dir(:orange_base, "priv/repo/tenant_migrations")
end