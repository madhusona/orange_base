defmodule OrangeBaseWeb.OpenApi.Operations.NoticeOperation do
  alias OpenApiSpex.Operation

  alias OrangeBaseWeb.OpenApi.Schemas.{
    NoticeRequest,
    NoticeResponse,
    NoticesResponse,
    ErrorResponse
  }

  def operation(:index) do
    %Operation{
      tags: ["Notices"],
      summary: "List notices",
      description: "Returns all active notices.",
      security: [%{"bearerAuth" => []}],
      responses: %{
        200 => Operation.response("Notices list", "application/json", NoticesResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:deleted) do
    %Operation{
      tags: ["Notices"],
      summary: "List deleted notices",
      description: "Returns all soft-deleted notices.",
      security: [%{"bearerAuth" => []}],
      responses: %{
        200 => Operation.response("Deleted notices list", "application/json", NoticesResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:create) do
    %Operation{
      tags: ["Notices"],
      summary: "Create notice",
      description: "Creates a new notice.",
      security: [%{"bearerAuth" => []}],
      requestBody:
        Operation.request_body(
          "Notice payload",
          "application/json",
          NoticeRequest,
          required: true
        ),
      responses: %{
        201 => Operation.response("Created notice", "application/json", NoticeResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        422 => Operation.response("Validation error", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:show) do
    %Operation{
      tags: ["Notices"],
      summary: "Show notice",
      description: "Returns a single notice by ID.",
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:id, :path, :integer, "Notice ID", required: true)
      ],
      responses: %{
        200 => Operation.response("Notice details", "application/json", NoticeResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Notice not found", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:update) do
    %Operation{
      tags: ["Notices"],
      summary: "Update notice",
      description: "Updates an existing notice.",
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:id, :path, :integer, "Notice ID", required: true)
      ],
      requestBody:
        Operation.request_body(
          "Notice payload",
          "application/json",
          NoticeRequest,
          required: true
        ),
      responses: %{
        200 => Operation.response("Updated notice", "application/json", NoticeResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Notice not found", "application/json", ErrorResponse),
        422 => Operation.response("Validation error", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:delete) do
    %Operation{
      tags: ["Notices"],
      summary: "Delete notice",
      description: "Soft deletes a notice.",
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:id, :path, :integer, "Notice ID", required: true)
      ],
      responses: %{
        204 => %OpenApiSpex.Response{
          description: "Notice deleted successfully"
        },
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Notice not found", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:restore) do
    %Operation{
      tags: ["Notices"],
      summary: "Restore notice",
      description: "Restores a soft-deleted notice.",
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:id, :path, :integer, "Notice ID", required: true)
      ],
      responses: %{
        200 => Operation.response("Restored notice", "application/json", NoticeResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Notice not found", "application/json", ErrorResponse)
      }
    }
  end
end
