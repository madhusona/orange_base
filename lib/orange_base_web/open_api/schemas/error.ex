defmodule OrangeBaseWeb.OpenApi.Schemas.ErrorResponse do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "ErrorResponse",
    description: "Standard API error response",
    type: :object,
    properties: %{
      error: %Schema{
        type: :string,
        example: "Something went wrong"
      },
      errors: %Schema{
        type: :object,
        additionalProperties: true,
        nullable: true
      }
    }
  })
end
