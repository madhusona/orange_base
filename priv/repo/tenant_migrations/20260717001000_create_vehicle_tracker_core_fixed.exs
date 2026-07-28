defmodule OrangeBase.Repo.TenantMigrations.CreateVehicleTrackerCore do
  use Ecto.Migration

  def change do
    # Ecto applies the migrator prefix to table/index DDL, but raw SQL passed to
    # execute/1 is not automatically schema-qualified. Resolve the active tenant
    # prefix once and use it for all raw SQL in this migration.
    tenant_prefix =
      prefix() ||
        raise "vehicle tracker tenant migration requires a schema prefix"

    vehicle_types_table = ~s("#{tenant_prefix}"."vehicle_types")

    create table(:vehicle_types) do
      add :code, :string, null: false
      add :name, :string, null: false
      add :category, :string, null: false, default: "passenger"
      add :active, :boolean, null: false, default: true
      add :metadata, :map, null: false, default: %{}
      add :created_by_id, :bigint
      add :updated_by_id, :bigint

      timestamps(type: :utc_datetime)
    end

    create unique_index(:vehicle_types, [:code])
    create index(:vehicle_types, [:active, :category])

    execute(
      """
      INSERT INTO #{vehicle_types_table}
        (code, name, category, active, metadata, inserted_at, updated_at)
      VALUES
        ('auto_rickshaw', 'Auto Rickshaw', 'passenger', TRUE, '{}', NOW(), NOW()),
        ('car', 'Car', 'passenger', TRUE, '{}', NOW(), NOW()),
        ('van', 'Van', 'passenger', TRUE, '{}', NOW(), NOW()),
        ('school_bus', 'School Bus', 'passenger', TRUE, '{}', NOW(), NOW()),
        ('bus', 'Bus', 'passenger', TRUE, '{}', NOW(), NOW()),
        ('two_wheeler', 'Two Wheeler', 'passenger', TRUE, '{}', NOW(), NOW()),
        ('truck', 'Truck', 'goods', TRUE, '{}', NOW(), NOW()),
        ('delivery_vehicle', 'Delivery Vehicle', 'goods', TRUE, '{}', NOW(), NOW()),
        ('ambulance', 'Ambulance', 'emergency', TRUE, '{}', NOW(), NOW()),
        ('other', 'Other', 'other', TRUE, '{}', NOW(), NOW())
      ON CONFLICT (code) DO NOTHING
      """,
      """
      DELETE FROM #{vehicle_types_table}
      WHERE code IN (
        'auto_rickshaw',
        'car',
        'van',
        'school_bus',
        'bus',
        'two_wheeler',
        'truck',
        'delivery_vehicle',
        'ambulance',
        'other'
      )
      """
    )

    create table(:vehicles) do
      add :vehicle_type_id, references(:vehicle_types, on_delete: :restrict), null: false
      add :registration_number, :string, null: false
      add :display_name, :string
      add :make, :string
      add :model, :string
      add :variant, :string
      add :manufacture_year, :integer
      add :color, :string
      add :fuel_type, :string
      add :seating_capacity, :integer
      add :load_capacity_kg, :decimal, precision: 12, scale: 2
      add :ownership_type, :string, null: false, default: "owned"
      add :owner_name, :string
      add :chassis_number, :string
      add :engine_number, :string
      add :status, :string, null: false, default: "active"
      add :notes, :text
      add :metadata, :map, null: false, default: %{}

      add :deleted_at, :utc_datetime
      add :deleted_by_id, :bigint
      add :purge_after, :utc_datetime
      add :created_by_id, :bigint
      add :updated_by_id, :bigint

      timestamps(type: :utc_datetime)
    end

    create unique_index(:vehicles, [:registration_number],
             where: "deleted_at IS NULL",
             name: :vehicles_registration_number_active_index
           )

    create unique_index(:vehicles, [:chassis_number],
             where: "chassis_number IS NOT NULL AND deleted_at IS NULL",
             name: :vehicles_chassis_number_active_index
           )

    create index(:vehicles, [:vehicle_type_id])
    create index(:vehicles, [:status])

    create table(:vehicle_person_assignments) do
      add :vehicle_id, references(:vehicles, on_delete: :delete_all), null: false

      # OrangeBase users are stored in the public schema. This is intentionally
      # a scalar ID; the context validates tenant membership in the public schema.
      add :user_id, :bigint, null: false

      add :assignment_role, :string, null: false
      add :valid_from, :date, null: false
      add :valid_until, :date
      add :is_primary, :boolean, null: false, default: false
      add :status, :string, null: false, default: "active"
      add :shift_start, :time
      add :shift_end, :time
      add :notes, :text
      add :created_by_id, :bigint
      add :updated_by_id, :bigint

      timestamps(type: :utc_datetime)
    end

    create index(:vehicle_person_assignments, [:vehicle_id])
    create index(:vehicle_person_assignments, [:user_id])
    create index(:vehicle_person_assignments, [:assignment_role, :status])

    create unique_index(:vehicle_person_assignments, [:vehicle_id, :assignment_role],
             where: "is_primary = TRUE AND status = 'active' AND valid_until IS NULL",
             name: :vehicle_one_primary_person_per_role_index
           )

    create table(:vehicle_devices) do
      add :vehicle_id, references(:vehicles, on_delete: :delete_all), null: false
      add :device_type, :string, null: false, default: "gps_hardware"
      add :device_uid, :string, null: false
      add :imei, :string
      add :sim_number, :string
      add :mobile_number, :string
      add :provider, :string
      add :token_hash, :string, null: false
      add :status, :string, null: false, default: "active"
      add :installed_at, :utc_datetime
      add :removed_at, :utc_datetime
      add :last_seen_at, :utc_datetime
      add :firmware_version, :string
      add :metadata, :map, null: false, default: %{}
      add :created_by_id, :bigint
      add :updated_by_id, :bigint

      timestamps(type: :utc_datetime)
    end

    create unique_index(:vehicle_devices, [:device_uid])

    create unique_index(:vehicle_devices, [:imei],
             where: "imei IS NOT NULL",
             name: :vehicle_devices_imei_index
           )

    create index(:vehicle_devices, [:vehicle_id, :status])
    create index(:vehicle_devices, [:last_seen_at])

    create table(:vehicle_documents) do
      add :vehicle_id, references(:vehicles, on_delete: :delete_all), null: false
      add :document_type, :string, null: false
      add :document_number, :string
      add :issued_on, :date
      add :expires_on, :date
      add :status, :string, null: false, default: "valid"
      add :notes, :text
      add :metadata, :map, null: false, default: %{}
      add :created_by_id, :bigint
      add :updated_by_id, :bigint

      timestamps(type: :utc_datetime)
    end

    create index(:vehicle_documents, [:vehicle_id])
    create index(:vehicle_documents, [:document_type])
    create index(:vehicle_documents, [:expires_on])

    create table(:vehicle_trips) do
      add :vehicle_id, references(:vehicles, on_delete: :restrict), null: false
      add :primary_operator_user_id, :bigint
      add :service_type, :string, null: false, default: "other"
      add :reference_type, :string
      add :reference_id, :string
      add :status, :string, null: false, default: "planned"
      add :scheduled_start_at, :utc_datetime
      add :actual_start_at, :utc_datetime
      add :scheduled_end_at, :utc_datetime
      add :actual_end_at, :utc_datetime
      add :origin_name, :string
      add :origin_latitude, :float
      add :origin_longitude, :float
      add :destination_name, :string
      add :destination_latitude, :float
      add :destination_longitude, :float
      add :passenger_count, :integer
      add :distance_metres, :bigint
      add :duration_seconds, :bigint
      add :notes, :text
      add :metadata, :map, null: false, default: %{}
      add :created_by_id, :bigint
      add :updated_by_id, :bigint

      timestamps(type: :utc_datetime)
    end

    create index(:vehicle_trips, [:vehicle_id, :status])
    create index(:vehicle_trips, [:primary_operator_user_id])
    create index(:vehicle_trips, [:service_type])
    create index(:vehicle_trips, [:actual_start_at])

    create unique_index(:vehicle_trips, [:vehicle_id],
             where: "status IN ('started', 'paused')",
             name: :vehicle_one_running_trip_index
           )

    create table(:vehicle_current_locations) do
      add :vehicle_id, references(:vehicles, on_delete: :delete_all), null: false
      add :device_id, references(:vehicle_devices, on_delete: :restrict), null: false
      add :trip_id, references(:vehicle_trips, on_delete: :nilify_all)
      add :latitude, :float, null: false
      add :longitude, :float, null: false
      add :speed_kph, :float, null: false, default: 0.0
      add :heading, :float
      add :altitude, :float
      add :accuracy_metres, :float
      add :ignition_status, :boolean
      add :source, :string, null: false, default: "device"
      add :recorded_at, :utc_datetime, null: false
      add :received_at, :utc_datetime, null: false

      timestamps(type: :utc_datetime)
    end

    create unique_index(:vehicle_current_locations, [:vehicle_id])
    create index(:vehicle_current_locations, [:trip_id])
    create index(:vehicle_current_locations, [:recorded_at])

    create table(:vehicle_location_points) do
      add :vehicle_id, references(:vehicles, on_delete: :delete_all), null: false
      add :device_id, references(:vehicle_devices, on_delete: :restrict), null: false
      add :trip_id, references(:vehicle_trips, on_delete: :nilify_all)
      add :latitude, :float, null: false
      add :longitude, :float, null: false
      add :speed_kph, :float, null: false, default: 0.0
      add :heading, :float
      add :altitude, :float
      add :accuracy_metres, :float
      add :ignition_status, :boolean
      add :source, :string, null: false, default: "device"
      add :recorded_at, :utc_datetime, null: false
      add :received_at, :utc_datetime, null: false
      add :metadata, :map, null: false, default: %{}

      timestamps(type: :utc_datetime, updated_at: false)
    end

    create index(:vehicle_location_points, [:vehicle_id, :recorded_at])
    create index(:vehicle_location_points, [:trip_id, :recorded_at])
    create index(:vehicle_location_points, [:device_id, :recorded_at])

    create table(:vehicle_tracking_tokens) do
      add :vehicle_id, references(:vehicles, on_delete: :delete_all), null: false
      add :trip_id, references(:vehicle_trips, on_delete: :delete_all)
      add :token_hash, :string, null: false
      add :purpose, :string, null: false, default: "live_tracking"
      add :valid_from, :utc_datetime
      add :expires_at, :utc_datetime, null: false
      add :revoked_at, :utc_datetime
      add :maximum_uses, :integer
      add :access_count, :integer, null: false, default: 0
      add :last_accessed_at, :utc_datetime
      add :created_by_id, :bigint
      add :updated_by_id, :bigint

      timestamps(type: :utc_datetime)
    end

    create unique_index(:vehicle_tracking_tokens, [:token_hash])
    create index(:vehicle_tracking_tokens, [:vehicle_id, :expires_at])
    create index(:vehicle_tracking_tokens, [:trip_id])
  end
end
