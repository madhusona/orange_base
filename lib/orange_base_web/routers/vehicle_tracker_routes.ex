defmodule OrangeBaseWeb.Routers.VehicleTrackerRoutes do
  defmacro vehicle_tracker_routes do
    quote do
      pipeline :vehicle_tracker_module_enabled do
        plug OrangeBaseWeb.Plugs.ModuleEnabled, "vehicle_tracker"
      end

      pipeline :vehicle_device_auth do
        plug OrangeBaseWeb.Plugs.VehicleDeviceAuth
      end

      pipeline :vehicle_tracker_read do
        plug OrangeBaseWeb.Plugs.RequirePermission, "vehicle_tracker.read"
      end

      pipeline :vehicle_tracker_create do
        plug OrangeBaseWeb.Plugs.RequirePermission, "vehicle_tracker.create"
      end

      pipeline :vehicle_tracker_update do
        plug OrangeBaseWeb.Plugs.RequirePermission, "vehicle_tracker.update"
      end

      pipeline :vehicle_tracker_delete do
        plug OrangeBaseWeb.Plugs.RequirePermission, "vehicle_tracker.delete"
      end

      pipeline :vehicle_tracker_restore do
        plug OrangeBaseWeb.Plugs.RequirePermission, "vehicle_tracker.restore"
      end

      pipeline :vehicle_tracker_manage_types do
        plug OrangeBaseWeb.Plugs.RequirePermission, "vehicle_tracker.manage_types"
      end

      pipeline :vehicle_tracker_assign_people do
        plug OrangeBaseWeb.Plugs.RequirePermission, "vehicle_tracker.assign_people"
      end

      pipeline :vehicle_tracker_manage_devices do
        plug OrangeBaseWeb.Plugs.RequirePermission, "vehicle_tracker.manage_devices"
      end

      pipeline :vehicle_tracker_manage_documents do
        plug OrangeBaseWeb.Plugs.RequirePermission, "vehicle_tracker.manage_documents"
      end

      pipeline :vehicle_tracker_manage_trips do
        plug OrangeBaseWeb.Plugs.RequirePermission, "vehicle_tracker.manage_trips"
      end

      pipeline :vehicle_tracker_view_tracking do
        plug OrangeBaseWeb.Plugs.RequirePermission, "vehicle_tracker.view_tracking"
      end

      pipeline :vehicle_tracker_share_tracking do
        plug OrangeBaseWeb.Plugs.RequirePermission, "vehicle_tracker.share_tracking"
      end

      # GPS devices authenticate with tenant/device headers, not a user JWT.
      scope "/api/vehicle-tracker/device", OrangeBaseWeb.API.VehicleTracker do
        pipe_through [:api, :vehicle_device_auth]

        post "/locations", DeviceLocationController, :ingest
      end

      # Time-limited public tracking link.
      scope "/api/public/vehicle-tracker", OrangeBaseWeb.API.VehicleTracker do
        pipe_through [:api]

        get "/:tenant_schema/:token/latest", PublicTrackingController, :latest
      end

      # Read registry.
      scope "/api/vehicle-tracker", OrangeBaseWeb.API.VehicleTracker do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :vehicle_tracker_module_enabled,
          :vehicle_tracker_read
        ]

        get "/vehicle-types", VehicleTypeController, :index
        get "/vehicles", VehicleController, :index
        get "/vehicles/deleted", VehicleController, :deleted
        get "/vehicles/:id", VehicleController, :show
        get "/vehicles/:vehicle_id/people", AssociationController, :person_index
        get "/vehicles/:vehicle_id/devices", AssociationController, :device_index
        get "/vehicles/:vehicle_id/documents", AssociationController, :document_index
      end

      # Vehicle types.
      scope "/api/vehicle-tracker", OrangeBaseWeb.API.VehicleTracker do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :vehicle_tracker_module_enabled,
          :vehicle_tracker_manage_types
        ]

        post "/vehicle-types", VehicleTypeController, :create
        patch "/vehicle-types/:id", VehicleTypeController, :update
      end

      # Vehicle CRUD.
      scope "/api/vehicle-tracker", OrangeBaseWeb.API.VehicleTracker do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :vehicle_tracker_module_enabled,
          :vehicle_tracker_create
        ]

        post "/vehicles", VehicleController, :create
      end

      scope "/api/vehicle-tracker", OrangeBaseWeb.API.VehicleTracker do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :vehicle_tracker_module_enabled,
          :vehicle_tracker_update
        ]

        put "/vehicles/:id", VehicleController, :update
        patch "/vehicles/:id", VehicleController, :update
      end

      scope "/api/vehicle-tracker", OrangeBaseWeb.API.VehicleTracker do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :vehicle_tracker_module_enabled,
          :vehicle_tracker_delete
        ]

        delete "/vehicles/:id", VehicleController, :delete
      end

      scope "/api/vehicle-tracker", OrangeBaseWeb.API.VehicleTracker do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :vehicle_tracker_module_enabled,
          :vehicle_tracker_restore
        ]

        post "/vehicles/:id/restore", VehicleController, :restore
      end

      # Personnel assignments.
      scope "/api/vehicle-tracker", OrangeBaseWeb.API.VehicleTracker do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :vehicle_tracker_module_enabled,
          :vehicle_tracker_assign_people
        ]

        post "/vehicles/:vehicle_id/people", AssociationController, :person_create
        post "/vehicles/:vehicle_id/people/:id/end", AssociationController, :person_end
      end

      # Devices.
      scope "/api/vehicle-tracker", OrangeBaseWeb.API.VehicleTracker do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :vehicle_tracker_module_enabled,
          :vehicle_tracker_manage_devices
        ]

        post "/vehicles/:vehicle_id/devices", AssociationController, :device_create
        patch "/vehicles/:vehicle_id/devices/:id", AssociationController, :device_update

        post "/vehicles/:vehicle_id/devices/:id/rotate-token",
             AssociationController,
             :device_rotate_token

        post "/vehicles/:vehicle_id/devices/:id/remove", AssociationController, :device_remove
      end

      # Documents.
      scope "/api/vehicle-tracker", OrangeBaseWeb.API.VehicleTracker do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :vehicle_tracker_module_enabled,
          :vehicle_tracker_manage_documents
        ]

        post "/vehicles/:vehicle_id/documents", AssociationController, :document_create
        patch "/vehicles/:vehicle_id/documents/:id", AssociationController, :document_update
        delete "/vehicles/:vehicle_id/documents/:id", AssociationController, :document_delete
      end

      # Trips.
      scope "/api/vehicle-tracker", OrangeBaseWeb.API.VehicleTracker do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :vehicle_tracker_module_enabled,
          :vehicle_tracker_manage_trips
        ]

        get "/trips", TripController, :index
        get "/trips/:id", TripController, :show
        post "/trips", TripController, :create
        patch "/trips/:id", TripController, :update
        post "/trips/:id/start", TripController, :start
        post "/trips/:id/pause", TripController, :pause
        post "/trips/:id/resume", TripController, :resume
        post "/trips/:id/complete", TripController, :complete
        post "/trips/:id/cancel", TripController, :cancel
      end

      # Live/latest/history tracking.
      scope "/api/vehicle-tracker", OrangeBaseWeb.API.VehicleTracker do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :vehicle_tracker_module_enabled,
          :vehicle_tracker_view_tracking
        ]

        get "/tracking/latest", TrackingController, :fleet_latest
        get "/vehicles/:vehicle_id/tracking/latest", TrackingController, :latest
        get "/vehicles/:vehicle_id/tracking/history", TrackingController, :history
      end

      # Public-link management.
      scope "/api/vehicle-tracker", OrangeBaseWeb.API.VehicleTracker do
        pipe_through [
          :api,
          :api_auth,
          :set_tenant,
          :vehicle_tracker_module_enabled,
          :vehicle_tracker_share_tracking
        ]

        get "/vehicles/:vehicle_id/tracking-links", PublicTrackingController, :index
        post "/vehicles/:vehicle_id/tracking-links", PublicTrackingController, :create
        post "/vehicles/:vehicle_id/tracking-links/:id/revoke", PublicTrackingController, :revoke
      end
    end
  end
end
