defmodule OrangeBaseWeb.OpenApi.Operations.LanguageCoachSessionOperation do
  alias OpenApiSpex.Operation
  alias OrangeBaseWeb.OpenApi.Schemas.LanguageCoachSessionRequest

  def operation(:programmes),
    do: %Operation{
      tags: ["Language Coach - Programmes"],
      summary: "List programmes",
      security: [%{"bearerAuth" => []}],
      responses: %{
        200 =>
          Operation.response("Programmes", "application/json", %OpenApiSpex.Schema{type: :object})
      }
    }

  def operation(:create),
    do: %Operation{
      tags: ["Language Coach - Conversations"],
      summary: "Start conversation session",
      security: [%{"bearerAuth" => []}],
      requestBody:
        Operation.request_body("Session", "application/json", LanguageCoachSessionRequest,
          required: true
        ),
      responses: %{
        201 =>
          Operation.response("Session", "application/json", %OpenApiSpex.Schema{type: :object})
      }
    }

  def operation(:show),
    do: %Operation{
      tags: ["Language Coach - Conversations"],
      summary: "Get session",
      security: [%{"bearerAuth" => []}],
      parameters: [Operation.parameter(:id, :path, :integer, "Session ID", required: true)],
      responses: %{
        200 =>
          Operation.response("Session", "application/json", %OpenApiSpex.Schema{type: :object})
      }
    }
end
