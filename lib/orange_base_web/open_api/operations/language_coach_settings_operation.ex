defmodule OrangeBaseWeb.OpenApi.Operations.LanguageCoachSettingsOperation do
  alias OpenApiSpex.Operation

  alias OrangeBaseWeb.OpenApi.Schemas.{
    LanguageCoachSettingsRequest,
    LanguageCoachSettingsResponse,
    ErrorResponse
  }

  def operation(:show),
    do: %Operation{
      tags: ["Language Coach - Settings"],
      summary: "Get active AI provider and model settings",
      security: [%{"bearerAuth" => []}],
      responses: %{
        200 => Operation.response("Settings", "application/json", LanguageCoachSettingsResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse)
      }
    }

  def operation(:update),
    do: %Operation{
      tags: ["Language Coach - Settings"],
      summary: "Change providers/models without redeploying",
      description:
        "Increments configuration_version. Queued Oban jobs load the latest settings when they execute.",
      security: [%{"bearerAuth" => []}],
      requestBody:
        Operation.request_body("Settings", "application/json", LanguageCoachSettingsRequest,
          required: true
        ),
      responses: %{
        200 =>
          Operation.response(
            "Updated settings",
            "application/json",
            LanguageCoachSettingsResponse
          ),
        422 => Operation.response("Validation error", "application/json", ErrorResponse)
      }
    }
end
