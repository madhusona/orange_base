defmodule OrangeBaseWeb.API.VehicleTracker.PublicTrackingController do
  use OrangeBaseWeb, :controller

  import Ecto.Query

  alias OrangeBase.Repo
  alias OrangeBase.Tenants.Tenant
  alias OrangeBase.Modules.{Module, TenantModule}
  alias OrangeBase.VehicleTracker.{PublicTracking, Registry, Vehicle}
  alias OrangeBaseWeb.APIResponse
  alias OrangeBaseWeb.API.VehicleTracker.Serializer
  alias OrangeBaseWeb.OpenApi.Operations.VehicleTrackerOperation

  action_fallback OrangeBaseWeb.FallbackController

  def open_api_operation(action), do: VehicleTrackerOperation.operation(:public_tracking, action)

  # Protected management endpoints

  def index(conn, %{"vehicle_id" => vehicle_id}) do
    vehicle = Registry.get_vehicle!(vehicle_id)
    data = PublicTracking.list_tokens(vehicle.id) |> Enum.map(&Serializer.tracking_token/1)
    APIResponse.success(conn, data)
  end

  def create(conn, %{"vehicle_id" => vehicle_id, "tracking_link" => params}) do
    vehicle = Registry.get_vehicle!(vehicle_id)

    case PublicTracking.create_token(vehicle, params, conn.assigns.current_user) do
      {:ok, tracking_token, plain_token} ->
        public_path =
          "/api/public/vehicle-tracker/#{conn.assigns.tenant_schema}/#{plain_token}/latest"

        APIResponse.success(
          conn,
          %{
            tracking_link: Serializer.tracking_token(tracking_token),
            token: plain_token,
            public_path: public_path
          },
          :created
        )

      {:error, %Ecto.Changeset{} = changeset} ->
        {:error, changeset}

      {:error, reason} ->
        public_error(conn, reason)
    end
  end

  def revoke(conn, %{"vehicle_id" => vehicle_id, "id" => id}) do
    vehicle = Registry.get_vehicle!(vehicle_id)

    with {:ok, token} <- PublicTracking.revoke_token(vehicle, id, conn.assigns.current_user) do
      APIResponse.success(conn, Serializer.tracking_token(token))
    end
  end

  # Public endpoint

  def latest(conn, %{"tenant_schema" => tenant_schema, "token" => plain_token}) do
    case resolve_public_tenant(tenant_schema) do
      {:ok, tenant} ->
        run_in_tenant(tenant.schema_name, fn ->
          case PublicTracking.resolve_token(plain_token) do
            {:ok, tracking_token, location} ->
              vehicle = Repo.get(Vehicle, tracking_token.vehicle_id)

              APIResponse.success(conn, %{
                vehicle:
                  if(vehicle,
                    do: %{
                      id: vehicle.id,
                      registration_number: vehicle.registration_number,
                      display_name: vehicle.display_name,
                      make: vehicle.make,
                      model: vehicle.model
                    },
                    else: nil
                  ),
                trip_id: tracking_token.trip_id,
                purpose: tracking_token.purpose,
                expires_at: tracking_token.expires_at,
                location: Serializer.location(location)
              })

            {:error, reason} ->
              public_error(conn, reason)
          end
        end)

      {:error, reason} ->
        public_error(conn, reason)
    end
  end

  defp resolve_public_tenant(schema_name) do
    tenant = Repo.get_by(Tenant, [schema_name: schema_name, status: "active"], prefix: "public")

    cond do
      is_nil(tenant) -> {:error, :tenant_not_found}
      not module_enabled?(tenant.id) -> {:error, :module_disabled}
      true -> {:ok, tenant}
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

  defp run_in_tenant(schema, fun) do
    previous_tenant = Repo.current_tenant()
    Repo.put_tenant(schema)

    try do
      fun.()
    after
      Repo.put_tenant(previous_tenant)
    end
  end

  defp public_error(conn, reason) do
    messages = %{
      tracking_token_invalid: "Tracking link is invalid, expired or revoked",
      tenant_not_found: "Tenant is unavailable",
      module_disabled: "Vehicle tracking is disabled",
      trip_not_found: "Trip was not found",
      trip_vehicle_mismatch: "Trip does not belong to this vehicle",
      invalid_expires_at: "expires_at must be an ISO-8601 date-time",
      expiry_must_be_future: "Tracking link expiry must be in the future"
    }

    status =
      if reason in [:tracking_token_invalid, :tenant_not_found],
        do: :not_found,
        else: :unprocessable_entity

    APIResponse.error(
      conn,
      to_string(reason),
      Map.get(messages, reason, "Public tracking operation failed"),
      status
    )
  end
end
