defmodule OrangeBase.VehicleTracker do
  @moduledoc """
  Generic, tenant-scoped fleet and live vehicle tracking.

  The core is intentionally use-case neutral. School transport, ride-hailing,
  employee shuttles, delivery fleets and other workflows can reference trips by
  `service_type`, `reference_type`, `reference_id` and `metadata`.
  """
end
