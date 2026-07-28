defmodule OrangeBase.VehicleTracker.SchemaTest do
  use ExUnit.Case, async: true

  alias OrangeBase.VehicleTracker.{
    VehicleType,
    Vehicle,
    PersonAssignment,
    LocationPoint,
    Trip
  }

  test "vehicle type code is normalized" do
    changeset = VehicleType.changeset(%VehicleType{}, %{code: "School Bus", name: "School Bus"})

    assert changeset.valid?
    assert Ecto.Changeset.get_change(changeset, :code) == "school_bus"
  end

  test "vehicle registration is normalized" do
    changeset =
      Vehicle.changeset(%Vehicle{}, %{
        vehicle_type_id: 1,
        registration_number: "tn 09 ab 1234",
        ownership_type: "owned",
        status: "active"
      })

    assert changeset.valid?
    assert Ecto.Changeset.get_change(changeset, :registration_number) == "TN09AB1234"
  end

  test "assignment end date cannot precede start date" do
    changeset =
      PersonAssignment.changeset(%PersonAssignment{}, %{
        vehicle_id: 1,
        user_id: 2,
        assignment_role: "driver",
        valid_from: ~D[2026-07-17],
        valid_until: ~D[2026-07-16],
        status: "active"
      })

    refute changeset.valid?
    assert "must be on or after valid_from" in errors_on(changeset).valid_until
  end

  test "GPS coordinates are validated" do
    changeset =
      LocationPoint.changeset(%LocationPoint{}, %{
        vehicle_id: 1,
        device_id: 1,
        latitude: 95.0,
        longitude: 79.8,
        speed_kph: 20.0,
        source: "device",
        recorded_at: ~U[2026-07-17 10:00:00Z],
        received_at: ~U[2026-07-17 10:00:01Z]
      })

    refute changeset.valid?
    assert errors_on(changeset).latitude != []
  end

  test "trip service type accepts generic workflow codes" do
    changeset =
      Trip.changeset(%Trip{}, %{
        vehicle_id: 1,
        service_type: "passenger_ride",
        status: "planned"
      })

    assert changeset.valid?
  end

  defp errors_on(changeset) do
    Ecto.Changeset.traverse_errors(changeset, fn {message, options} ->
      Enum.reduce(options, message, fn {key, value}, acc ->
        String.replace(acc, "%{#{key}}", to_string(value))
      end)
    end)
  end
end
