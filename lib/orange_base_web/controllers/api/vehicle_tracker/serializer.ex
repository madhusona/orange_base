defmodule OrangeBaseWeb.API.VehicleTracker.Serializer do
  alias OrangeBase.VehicleTracker.{
    VehicleType,
    Vehicle,
    PersonAssignment,
    Device,
    Document,
    Trip,
    CurrentLocation,
    LocationPoint,
    TrackingToken
  }

  def vehicle_type(%VehicleType{} = type) do
    %{
      id: type.id,
      code: type.code,
      name: type.name,
      category: type.category,
      active: type.active,
      metadata: type.metadata,
      inserted_at: type.inserted_at,
      updated_at: type.updated_at
    }
  end

  def vehicle(%Vehicle{} = vehicle) do
    %{
      id: vehicle.id,
      vehicle_type_id: vehicle.vehicle_type_id,
      vehicle_type: loaded_vehicle_type(vehicle.vehicle_type),
      registration_number: vehicle.registration_number,
      display_name: vehicle.display_name,
      make: vehicle.make,
      model: vehicle.model,
      variant: vehicle.variant,
      manufacture_year: vehicle.manufacture_year,
      color: vehicle.color,
      fuel_type: vehicle.fuel_type,
      seating_capacity: vehicle.seating_capacity,
      load_capacity_kg: vehicle.load_capacity_kg,
      ownership_type: vehicle.ownership_type,
      owner_name: vehicle.owner_name,
      chassis_number: vehicle.chassis_number,
      engine_number: vehicle.engine_number,
      status: vehicle.status,
      notes: vehicle.notes,
      metadata: vehicle.metadata,
      current_location: loaded_location(vehicle.current_location),
      deleted_at: vehicle.deleted_at,
      inserted_at: vehicle.inserted_at,
      updated_at: vehicle.updated_at
    }
  end

  def assignment(%PersonAssignment{} = assignment) do
    %{
      id: assignment.id,
      vehicle_id: assignment.vehicle_id,
      user_id: assignment.user_id,
      assignment_role: assignment.assignment_role,
      valid_from: assignment.valid_from,
      valid_until: assignment.valid_until,
      is_primary: assignment.is_primary,
      status: assignment.status,
      shift_start: assignment.shift_start,
      shift_end: assignment.shift_end,
      notes: assignment.notes,
      inserted_at: assignment.inserted_at,
      updated_at: assignment.updated_at
    }
  end

  def device(%Device{} = device) do
    %{
      id: device.id,
      vehicle_id: device.vehicle_id,
      device_type: device.device_type,
      device_uid: device.device_uid,
      imei: device.imei,
      sim_number: device.sim_number,
      mobile_number: device.mobile_number,
      provider: device.provider,
      status: device.status,
      installed_at: device.installed_at,
      removed_at: device.removed_at,
      last_seen_at: device.last_seen_at,
      firmware_version: device.firmware_version,
      metadata: device.metadata,
      inserted_at: device.inserted_at,
      updated_at: device.updated_at
    }
  end

  def document(%Document{} = document) do
    %{
      id: document.id,
      vehicle_id: document.vehicle_id,
      document_type: document.document_type,
      document_number: document.document_number,
      issued_on: document.issued_on,
      expires_on: document.expires_on,
      status: document.status,
      notes: document.notes,
      metadata: document.metadata,
      inserted_at: document.inserted_at,
      updated_at: document.updated_at
    }
  end

  def trip(%Trip{} = trip) do
    %{
      id: trip.id,
      vehicle_id: trip.vehicle_id,
      primary_operator_user_id: trip.primary_operator_user_id,
      service_type: trip.service_type,
      reference_type: trip.reference_type,
      reference_id: trip.reference_id,
      status: trip.status,
      scheduled_start_at: trip.scheduled_start_at,
      actual_start_at: trip.actual_start_at,
      scheduled_end_at: trip.scheduled_end_at,
      actual_end_at: trip.actual_end_at,
      origin_name: trip.origin_name,
      origin_latitude: trip.origin_latitude,
      origin_longitude: trip.origin_longitude,
      destination_name: trip.destination_name,
      destination_latitude: trip.destination_latitude,
      destination_longitude: trip.destination_longitude,
      passenger_count: trip.passenger_count,
      distance_metres: trip.distance_metres,
      duration_seconds: trip.duration_seconds,
      notes: trip.notes,
      metadata: trip.metadata,
      inserted_at: trip.inserted_at,
      updated_at: trip.updated_at
    }
  end

  def location(nil), do: nil

  def location(%CurrentLocation{} = location) do
    %{
      id: location.id,
      vehicle_id: location.vehicle_id,
      device_id: location.device_id,
      trip_id: location.trip_id,
      latitude: location.latitude,
      longitude: location.longitude,
      speed_kph: location.speed_kph,
      heading: location.heading,
      altitude: location.altitude,
      accuracy_metres: location.accuracy_metres,
      ignition_status: location.ignition_status,
      source: location.source,
      recorded_at: location.recorded_at,
      received_at: location.received_at
    }
  end

  def location_point(%LocationPoint{} = point) do
    %{
      id: point.id,
      vehicle_id: point.vehicle_id,
      device_id: point.device_id,
      trip_id: point.trip_id,
      latitude: point.latitude,
      longitude: point.longitude,
      speed_kph: point.speed_kph,
      heading: point.heading,
      altitude: point.altitude,
      accuracy_metres: point.accuracy_metres,
      ignition_status: point.ignition_status,
      source: point.source,
      recorded_at: point.recorded_at,
      received_at: point.received_at,
      metadata: point.metadata
    }
  end

  def tracking_token(%TrackingToken{} = token) do
    %{
      id: token.id,
      vehicle_id: token.vehicle_id,
      trip_id: token.trip_id,
      purpose: token.purpose,
      valid_from: token.valid_from,
      expires_at: token.expires_at,
      revoked_at: token.revoked_at,
      maximum_uses: token.maximum_uses,
      access_count: token.access_count,
      last_accessed_at: token.last_accessed_at,
      inserted_at: token.inserted_at
    }
  end

  defp loaded_vehicle_type(%Ecto.Association.NotLoaded{}), do: nil
  defp loaded_vehicle_type(nil), do: nil
  defp loaded_vehicle_type(type), do: vehicle_type(type)

  defp loaded_location(%Ecto.Association.NotLoaded{}), do: nil
  defp loaded_location(value), do: location(value)
end
