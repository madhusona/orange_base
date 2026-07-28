defmodule OrangeBaseWeb.Plugs.VehicleDeviceAuth do
  @moduledoc "Authenticates GPS hardware/mobile tracking devices without a user JWT."

  import Plug.Conn
  import Ecto.Query

  alias OrangeBase.Repo
  alias OrangeBase.Tenants.Tenant
  alias OrangeBase.Modules.{Module, TenantModule}
  alias OrangeBase.VehicleTracker.Registry
  alias OrangeBaseWeb.APIResponse

  def init(opts), do: opts

  def call(conn, _opts) do
    tenant_schema = first_header(conn, "x-tenant-schema")
    device_uid = first_header(conn, "x-device-uid")
    device_token = first_header(conn, "x-device-token")

    with {:ok, tenant} <- resolve_tenant(tenant_schema),
         true <- module_enabled?(tenant.id),
         :ok <- set_tenant(tenant.schema_name),
         device when not is_nil(device) <- Registry.get_active_device_by_uid(device_uid),
         true <- Registry.valid_device_token?(device, device_token) do
      conn
      |> assign(:tenant, tenant)
      |> assign(:tenant_schema, tenant.schema_name)
      |> assign(:current_device, device)
      |> register_before_send(fn response_conn ->
        Repo.put_tenant(nil)
        response_conn
      end)
    else
      {:error, :missing_tenant} ->
        deny(conn, "tenant_required", "X-Tenant-Schema header is required")

      {:error, :tenant_not_found} ->
        deny(conn, "tenant_not_found", "Tenant is unavailable")

      false ->
        deny(conn, "device_unauthorized", "Device credentials are invalid")

      nil ->
        deny(conn, "device_unauthorized", "Device credentials are invalid")

      _ ->
        deny(conn, "device_unauthorized", "Device credentials are invalid")
    end
  end

  defp resolve_tenant(nil), do: {:error, :missing_tenant}
  defp resolve_tenant(""), do: {:error, :missing_tenant}

  defp resolve_tenant(schema_name) do
    case Repo.get_by(Tenant, [schema_name: schema_name, status: "active"], prefix: "public") do
      %Tenant{} = tenant -> {:ok, tenant}
      nil -> {:error, :tenant_not_found}
    end
  end

  defp module_enabled?(tenant_id) do
    from(tm in TenantModule,
      join: m in Module,
      on: m.id == tm.module_id,
      where:
        tm.tenant_id == ^tenant_id and
          m.code == "vehicle_tracker" and
          m.enabled == true and
          tm.enabled == true,
      select: true,
      limit: 1
    )
    |> Repo.one(prefix: "public")
    |> Kernel.==(true)
  end

  defp set_tenant(schema) do
    Repo.put_tenant(schema)
    :ok
  end

  defp first_header(conn, name) do
    case get_req_header(conn, name) do
      [value | _] -> String.trim(value)
      _ -> nil
    end
  end

  defp deny(conn, code, message) do
    Repo.put_tenant(nil)

    conn
    |> APIResponse.error(code, message, :unauthorized)
    |> halt()
  end
end
