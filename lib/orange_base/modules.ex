defmodule OrangeBase.Modules do
  @moduledoc """
  Module Management module.

  Registry of installable modules (`Modules.Module`) plus their feature
  flags (`Modules.FeatureFlag`). Enabling/disabling here is what the
  `Plugs.RequireModuleEnabled` plug reads at request time.
  """

  import Ecto.Query, warn: false

  alias OrangeBase.Repo
  alias OrangeBase.Modules.{Module, FeatureFlag, TenantModule}
  alias OrangeBase.Core.{Pagination, Search}

  ## --- Modules ---

  def enable_module_for_tenant(%Module{} = module, tenant_id, current_user) do
    set_module_for_tenant(module, tenant_id, true, current_user)
  end

  def disable_module_for_tenant(%Module{} = module, tenant_id, current_user) do
    set_module_for_tenant(module, tenant_id, false, current_user)
  end

  defp set_module_for_tenant(%Module{} = module, tenant_id, enabled, current_user) do
    attrs = %{
      tenant_id: tenant_id,
      module_id: module.id,
      enabled: enabled,
      user_id: current_user.id
    }

    case Repo.get_by(TenantModule, [tenant_id: tenant_id, module_id: module.id], prefix: "public") do
      nil ->
        %TenantModule{}
        |> TenantModule.changeset(attrs)
        |> Repo.insert(prefix: "public")

      tenant_module ->
        tenant_module
        |> TenantModule.changeset(attrs)
        |> Repo.update(prefix: "public")
    end
  end

  def list_modules(params \\ %{}) do
    Module
    |> Search.search(params["q"], [:name, :code])
    |> order_by([m], asc: m.name)
    |> Pagination.paginate(params)
  end

  def get_module!(id), do: Repo.get!(Module, id)

  def get_module_by_code(code), do: Repo.get_by(Module, code: code)

  def enabled?(code) do
    case get_module_by_code(code) do
      %Module{enabled: true} -> true
      _ -> false
    end
  end

  def create_module(attrs, current_user) do
    %Module{}
    |> Module.changeset(attrs, scope(current_user))
    |> Repo.insert()
  end

  def update_module(%Module{} = module, attrs, current_user) do
    module
    |> Module.changeset(attrs, scope(current_user))
    |> Repo.update()
  end

  def set_enabled(%Module{} = module, enabled, current_user) when is_boolean(enabled) do
    attrs = %{"name" => module.name, "code" => module.code, "enabled" => enabled}

    module
    |> Module.changeset(attrs, scope(current_user))
    |> Repo.update()
  end

  def enable_module(module, current_user), do: set_enabled(module, true, current_user)
  def disable_module(module, current_user), do: set_enabled(module, false, current_user)

  ## --- Feature flags ---

  def list_feature_flags(module_code) do
    Repo.all(
      from f in FeatureFlag,
        where: f.module_code == ^module_code,
        order_by: [asc: f.feature_key]
    )
  end

  def feature_enabled?(module_code, feature_key) do
    case Repo.get_by(FeatureFlag, module_code: module_code, feature_key: feature_key) do
      %FeatureFlag{enabled: true} -> true
      _ -> false
    end
  end

  @doc """
  Creates or updates a feature flag. Looks the row up by
  (module_code, feature_key) so no unique index is required.
  """
  def set_feature_flag(attrs, current_user) do
    module_code = attrs["module_code"] || attrs[:module_code]
    feature_key = attrs["feature_key"] || attrs[:feature_key]

    case Repo.get_by(FeatureFlag, module_code: module_code, feature_key: feature_key) do
      nil -> %FeatureFlag{}
      existing -> existing
    end
    |> FeatureFlag.changeset(attrs, scope(current_user))
    |> Repo.insert_or_update()
  end

  defp scope(current_user), do: %{user: current_user}
end
