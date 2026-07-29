defmodule OrangeBaseWeb.OpenApi.Operations.LanguageCoachLearnerOperation do
  alias OpenApiSpex.Operation
  alias OrangeBaseWeb.OpenApi.Schemas.{LanguageCoachLearnerRequest, ErrorResponse}

  def operation(:index),
    do: %Operation{
      tags: ["Language Coach - Learners"],
      summary: "List learners",
      security: [%{"bearerAuth" => []}],
      responses: %{
        200 =>
          Operation.response("Learners", "application/json", %OpenApiSpex.Schema{type: :object})
      }
    }

  def operation(:create),
    do: %Operation{
      tags: ["Language Coach - Learners"],
      summary: "Create learner",
      security: [%{"bearerAuth" => []}],
      requestBody:
        Operation.request_body("Learner", "application/json", LanguageCoachLearnerRequest,
          required: true
        ),
      responses: %{
        201 =>
          Operation.response("Created", "application/json", %OpenApiSpex.Schema{type: :object}),
        422 => Operation.response("Validation", "application/json", ErrorResponse)
      }
    }
end
