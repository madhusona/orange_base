defmodule OrangeBaseWeb.OpenApi.Schemas.VehicleTrackerRequest do
  require OpenApiSpex

  OpenApiSpex.schema(%{
    title: "VehicleTrackerRequest",
    description: "Vehicle Tracker request payload. See endpoint examples in STEP_BY_STEP.md.",
    type: :object,
    additionalProperties: true
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.VehicleTrackerResponse do
  require OpenApiSpex

  OpenApiSpex.schema(%{
    title: "VehicleTrackerResponse",
    description: "Standard OrangeBase success response.",
    type: :object,
    additionalProperties: true
  })
end
