defmodule OrangeBaseWeb.OpenApi.Operations.VehicleTrackerOperation do
  alias OpenApiSpex.{Operation, Response}

  alias OrangeBaseWeb.OpenApi.Schemas.{
    VehicleTrackerRequest,
    VehicleTrackerResponse,
    ErrorResponse
  }

  def operation(resource, action) do
    config = config(resource, action)

    %Operation{
      tags: [config.tag],
      summary: config.summary,
      description: config.description,
      security: config.security,
      parameters: config.parameters,
      requestBody: request_body(config.request_body),
      responses: responses(config.success_status)
    }
  end

  defp config(:vehicle_type, :index), do: cfg("Vehicle Tracker - Types", "List vehicle types")

  defp config(:vehicle_type, :create),
    do: cfg("Vehicle Tracker - Types", "Create vehicle type", 201, true)

  defp config(:vehicle_type, :update),
    do: cfg("Vehicle Tracker - Types", "Update vehicle type", 200, true, [id_param()])

  defp config(:vehicle, :index), do: cfg("Vehicle Tracker - Vehicles", "List vehicles")
  defp config(:vehicle, :deleted), do: cfg("Vehicle Tracker - Vehicles", "List deleted vehicles")

  defp config(:vehicle, :show),
    do: cfg("Vehicle Tracker - Vehicles", "Show vehicle", 200, false, [id_param()])

  defp config(:vehicle, :create),
    do: cfg("Vehicle Tracker - Vehicles", "Create vehicle", 201, true)

  defp config(:vehicle, :update),
    do: cfg("Vehicle Tracker - Vehicles", "Update vehicle", 200, true, [id_param()])

  defp config(:vehicle, :delete),
    do: cfg("Vehicle Tracker - Vehicles", "Soft delete vehicle", 204, false, [id_param()])

  defp config(:vehicle, :restore),
    do: cfg("Vehicle Tracker - Vehicles", "Restore vehicle", 200, false, [id_param()])

  defp config(:association, :person_index),
    do:
      cfg("Vehicle Tracker - People", "List vehicle personnel", 200, false, [vehicle_id_param()])

  defp config(:association, :person_create),
    do:
      cfg("Vehicle Tracker - People", "Assign person to vehicle", 201, true, [vehicle_id_param()])

  defp config(:association, :person_end),
    do:
      cfg("Vehicle Tracker - People", "End personnel assignment", 200, false, [
        vehicle_id_param(),
        id_param()
      ])

  defp config(:association, :device_index),
    do:
      cfg("Vehicle Tracker - Devices", "List tracking devices", 200, false, [vehicle_id_param()])

  defp config(:association, :device_create),
    do:
      cfg("Vehicle Tracker - Devices", "Register tracking device", 201, true, [vehicle_id_param()])

  defp config(:association, :device_update),
    do:
      cfg("Vehicle Tracker - Devices", "Update tracking device", 200, true, [
        vehicle_id_param(),
        id_param()
      ])

  defp config(:association, :device_rotate_token),
    do:
      cfg("Vehicle Tracker - Devices", "Rotate device token", 200, false, [
        vehicle_id_param(),
        id_param()
      ])

  defp config(:association, :device_remove),
    do:
      cfg("Vehicle Tracker - Devices", "Remove tracking device", 200, false, [
        vehicle_id_param(),
        id_param()
      ])

  defp config(:association, :document_index),
    do:
      cfg("Vehicle Tracker - Documents", "List vehicle documents", 200, false, [
        vehicle_id_param()
      ])

  defp config(:association, :document_create),
    do:
      cfg("Vehicle Tracker - Documents", "Create vehicle document", 201, true, [
        vehicle_id_param()
      ])

  defp config(:association, :document_update),
    do:
      cfg("Vehicle Tracker - Documents", "Update vehicle document", 200, true, [
        vehicle_id_param(),
        id_param()
      ])

  defp config(:association, :document_delete),
    do:
      cfg("Vehicle Tracker - Documents", "Delete vehicle document", 204, false, [
        vehicle_id_param(),
        id_param()
      ])

  defp config(:trip, :index), do: cfg("Vehicle Tracker - Trips", "List trips")

  defp config(:trip, :show),
    do: cfg("Vehicle Tracker - Trips", "Show trip", 200, false, [id_param()])

  defp config(:trip, :create), do: cfg("Vehicle Tracker - Trips", "Create trip", 201, true)

  defp config(:trip, :update),
    do: cfg("Vehicle Tracker - Trips", "Update trip", 200, true, [id_param()])

  defp config(:trip, :start),
    do: cfg("Vehicle Tracker - Trips", "Start trip", 200, false, [id_param()])

  defp config(:trip, :pause),
    do: cfg("Vehicle Tracker - Trips", "Pause trip", 200, false, [id_param()])

  defp config(:trip, :resume),
    do: cfg("Vehicle Tracker - Trips", "Resume trip", 200, false, [id_param()])

  defp config(:trip, :complete),
    do: cfg("Vehicle Tracker - Trips", "Complete trip", 200, true, [id_param()])

  defp config(:trip, :cancel),
    do: cfg("Vehicle Tracker - Trips", "Cancel trip", 200, true, [id_param()])

  defp config(:tracking, :fleet_latest),
    do: cfg("Vehicle Tracker - Live Tracking", "Latest position of all vehicles")

  defp config(:tracking, :latest),
    do:
      cfg("Vehicle Tracker - Live Tracking", "Latest vehicle position", 200, false, [
        vehicle_id_param()
      ])

  defp config(:tracking, :history),
    do:
      cfg("Vehicle Tracker - Live Tracking", "Vehicle location history", 200, false, [
        vehicle_id_param()
      ])

  defp config(:device_location, :ingest) do
    cfg("Vehicle Tracker - Device API", "Ingest GPS location", 201, true, [], false)
  end

  defp config(:public_tracking, :index),
    do:
      cfg("Vehicle Tracker - Sharing", "List public tracking links", 200, false, [
        vehicle_id_param()
      ])

  defp config(:public_tracking, :create),
    do:
      cfg("Vehicle Tracker - Sharing", "Create public tracking link", 201, true, [
        vehicle_id_param()
      ])

  defp config(:public_tracking, :revoke),
    do:
      cfg("Vehicle Tracker - Sharing", "Revoke public tracking link", 200, false, [
        vehicle_id_param(),
        id_param()
      ])

  defp config(:public_tracking, :latest) do
    cfg(
      "Vehicle Tracker - Public",
      "Public latest vehicle position",
      200,
      false,
      [tenant_schema_param(), token_param()],
      false
    )
  end

  defp config(resource, action) do
    cfg("Vehicle Tracker", "#{resource} #{action}")
  end

  defp cfg(
         tag,
         summary,
         success_status \\ 200,
         request_body \\ false,
         parameters \\ [],
         secured \\ true
       ) do
    %{
      tag: tag,
      summary: summary,
      description: summary,
      success_status: success_status,
      request_body: request_body,
      parameters: parameters,
      security: if(secured, do: [%{"bearerAuth" => []}], else: [])
    }
  end

  defp request_body(false), do: nil

  defp request_body(true) do
    Operation.request_body(
      "Request payload",
      "application/json",
      VehicleTrackerRequest,
      required: true
    )
  end

  defp responses(204) do
    %{
      204 => %Response{description: "Operation completed"},
      401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
      403 => Operation.response("Forbidden", "application/json", ErrorResponse),
      404 => Operation.response("Not found", "application/json", ErrorResponse),
      422 => Operation.response("Validation error", "application/json", ErrorResponse)
    }
  end

  defp responses(status) do
    %{
      status => Operation.response("Success", "application/json", VehicleTrackerResponse),
      401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
      403 => Operation.response("Forbidden", "application/json", ErrorResponse),
      404 => Operation.response("Not found", "application/json", ErrorResponse),
      422 => Operation.response("Validation error", "application/json", ErrorResponse)
    }
  end

  defp id_param, do: Operation.parameter(:id, :path, :integer, "Record ID", required: true)

  defp vehicle_id_param,
    do: Operation.parameter(:vehicle_id, :path, :integer, "Vehicle ID", required: true)

  defp tenant_schema_param,
    do: Operation.parameter(:tenant_schema, :path, :string, "Tenant schema", required: true)

  defp token_param,
    do: Operation.parameter(:token, :path, :string, "Public tracking token", required: true)
end
