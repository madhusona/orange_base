defmodule OrangeBaseWeb.OpenApi.Operations.LanguageCoachTurnOperation do
  alias OpenApiSpex.Operation

  def operation(:create),
    do: %Operation{
      tags: ["Language Coach - Conversations"],
      summary: "Send learner voice message",
      description:
        "Multipart fields: audio and optional audio_duration_ms. Returns 202 while Oban processes the turn.",
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:session_id, :path, :integer, "Session ID", required: true)
      ],
      requestBody: %OpenApiSpex.RequestBody{
        required: true,
        content: %{
          "multipart/form-data" => %OpenApiSpex.MediaType{
            schema: %OpenApiSpex.Schema{
              type: :object,
              required: [:audio],
              properties: %{
                audio: %OpenApiSpex.Schema{type: :string, format: :binary},
                audio_duration_ms: %OpenApiSpex.Schema{type: :integer}
              }
            }
          }
        }
      },
      responses: %{
        202 =>
          Operation.response("Queued turn", "application/json", %OpenApiSpex.Schema{type: :object})
      }
    }

  def operation(:show),
    do: %Operation{
      tags: ["Language Coach - Conversations"],
      summary: "Get processed turn",
      security: [%{"bearerAuth" => []}],
      parameters: [Operation.parameter(:id, :path, :integer, "Turn ID", required: true)],
      responses: %{
        200 => Operation.response("Turn", "application/json", %OpenApiSpex.Schema{type: :object})
      }
    }
end
