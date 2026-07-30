defmodule OrangeBase.Tenants do
  @moduledoc """
  Global tenant administration.

  Tenant records and tenant-management permissions live in the `public`
  schema. Creating a tenant also provisions and migrates its PostgreSQL
  schema. Deleting a tenant is intentionally guarded because it permanently
  removes the tenant schema and all data stored inside it.
  """

  import Ecto.Query, warn: false

  alias Ecto.{Changeset, Multi}
  alias OrangeBase.Accounts.User
  alias OrangeBase.Core.{Pagination, Search}
  alias OrangeBase.Modules.TenantModule
  alias OrangeBase.Repo
  alias OrangeBase.Tenancy
  alias OrangeBase.Tenants.Tenant

  @search_fields [:name, :schema_name]

  def list_tenants(params \\ %{}) do
    Tenant
    |> Search.search(params["q"], @search_fields)
    |> maybe_filter_status(params["status"])
    |> order_by([tenant], asc: tenant.name)
    |> Pagination.paginate(params)
  end

  def get_tenant!(id), do: Repo.get!(Tenant, id, prefix: "public")

  @doc """
  Inserts the public tenant record, creates the PostgreSQL schema, and runs all
  tenant migrations.

  If schema provisioning fails, the new tenant record and any partially
  created schema are removed.
  """
  def create_tenant(attrs) when is_map(attrs) do
    changeset = Tenant.changeset(%Tenant{}, attrs)

    case Repo.insert(changeset, prefix: "public") do
      {:ok, tenant} ->
        provision_tenant_schema(tenant, changeset)

      {:error, %Changeset{} = changeset} ->
        {:error, changeset}
    end
  end

  @doc """
  Permanently deletes a tenant.

  Safety rules:

    * A user cannot delete the tenant assigned to their own account.
    * A tenant cannot be deleted while users are assigned to it.
    * Tenant-module mappings are removed automatically.
    * The PostgreSQL tenant schema is dropped in the same transaction.

  This operation is irreversible.
  """
  def delete_tenant(%Tenant{} = tenant, current_user) do
    with :ok <- ensure_not_current_tenant(tenant, current_user) do
      tenant
      |> delete_multi()
      |> Repo.transaction()
      |> normalize_delete_result(tenant)
    end
  end

  defp provision_tenant_schema(%Tenant{} = tenant, original_changeset) do
    try do
      Tenancy.create_schema(tenant.schema_name)
      {:ok, tenant}
    rescue
      exception ->
        safe_drop_schema(tenant.schema_name)
        Repo.delete(tenant, prefix: "public")

        {:error,
         Changeset.add_error(
           original_changeset,
           :schema_name,
           "could not provision tenant schema: #{Exception.message(exception)}"
         )}
    end
  end

  defp safe_drop_schema(schema_name) do
    Tenancy.drop_schema(schema_name)
  rescue
    _ -> :ok
  end

  defp ensure_not_current_tenant(%Tenant{id: tenant_id}, %{tenant_id: tenant_id}) do
    {:error,
     %Tenant{}
     |> Changeset.change()
     |> Changeset.add_error(:id, "cannot delete the tenant assigned to your own user account")}
  end

  defp ensure_not_current_tenant(_tenant, _current_user), do: :ok

  defp delete_multi(%Tenant{} = tenant) do
    Multi.new()
    |> Multi.run(:guard_users, fn repo, _changes ->
      user_count =
        User
        |> where([user], user.tenant_id == ^tenant.id)
        |> repo.aggregate(:count, :id, prefix: "public")

      if user_count == 0 do
        {:ok, :no_users}
      else
        changeset =
          tenant
          |> Changeset.change()
          |> Changeset.add_error(
            :id,
            "cannot delete tenant while #{user_count} user(s) are assigned to it"
          )

        {:error, changeset}
      end
    end)
    |> Multi.delete_all(
      :tenant_modules,
      from(tenant_module in TenantModule, where: tenant_module.tenant_id == ^tenant.id),
      prefix: "public"
    )
    |> Multi.delete(:tenant, tenant, prefix: "public")
    |> Multi.run(:drop_schema, fn _repo, _changes ->
      try do
        Tenancy.drop_schema(tenant.schema_name)
        {:ok, tenant.schema_name}
      rescue
        exception -> {:error, exception}
      end
    end)
  end

  defp normalize_delete_result({:ok, %{tenant: tenant}}, _original), do: {:ok, tenant}

  defp normalize_delete_result(
         {:error, :guard_users, %Changeset{} = changeset, _changes},
         _tenant
       ),
       do: {:error, changeset}

  defp normalize_delete_result({:error, :tenant, %Changeset{} = changeset, _changes}, _tenant),
    do: {:error, changeset}

  defp normalize_delete_result({:error, :drop_schema, exception, _changes}, tenant) do
    {:error,
     tenant
     |> Changeset.change()
     |> Changeset.add_error(
       :schema_name,
       "could not drop tenant schema: #{Exception.message(exception)}"
     )}
  end

  defp maybe_filter_status(query, nil), do: query
  defp maybe_filter_status(query, ""), do: query

  defp maybe_filter_status(query, status) when is_binary(status) do
    where(query, [tenant], tenant.status == ^status)
  end
end
