defmodule OrangeBaseWeb.OpenApi.Operations.PermissionOperation do
  alias OpenApiSpex.{Operation, Response}

  alias OrangeBaseWeb.OpenApi.Schemas.{
    ErrorResponse,
    PermissionRequest,
    PermissionResponse,
    PermissionsResponse
  }

  def operation(:index) do
    %Operation{
      operationId: "PermissionController.index",
      tags: ["Access - Permissions"],
      summary: "List permissions",
      description:
        "Lists permissions available for assignment to roles. Requires permissions.read.",
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:module, :query, :string, "Filter by module code", required: false),
        Operation.parameter(:q, :query, :string, "Search name, code, or module", required: false),
        Operation.parameter(:page, :query, :integer, "Page number", required: false),
        Operation.parameter(:page_size, :query, :integer, "Items per page", required: false)
      ],
      responses: %{
        200 => Operation.response("Permissions list", "application/json", PermissionsResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:show) do
    %Operation{
      operationId: "PermissionController.show",
      tags: ["Access - Permissions"],
      summary: "Show permission",
      description: "Returns one permission. Requires permissions.read.",
      security: [%{"bearerAuth" => []}],
      parameters: [permission_id_parameter()],
      responses: %{
        200 => Operation.response("Permission details", "application/json", PermissionResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Permission not found", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:create) do
    %Operation{
      operationId: "PermissionController.create",
      tags: ["Access - Permissions"],
      summary: "Create permission",
      description:
        "Creates a permission. The code should use module.action format. Requires permissions.write.",
      security: [%{"bearerAuth" => []}],
      requestBody:
        Operation.request_body(
          "Permission payload",
          "application/json",
          PermissionRequest,
          required: true
        ),
      responses: %{
        201 => Operation.response("Created permission", "application/json", PermissionResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        422 => Operation.response("Validation error", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:update) do
    %Operation{
      operationId: "PermissionController.update",
      tags: ["Access - Permissions"],
      summary: "Update permission",
      description:
        "Updates a permission. Avoid changing a code already used by route pipelines. Requires permissions.write.",
      security: [%{"bearerAuth" => []}],
      parameters: [permission_id_parameter()],
      requestBody:
        Operation.request_body(
          "Permission payload",
          "application/json",
          PermissionRequest,
          required: true
        ),
      responses: %{
        200 => Operation.response("Updated permission", "application/json", PermissionResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Permission not found", "application/json", ErrorResponse),
        422 => Operation.response("Validation error", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:delete) do
    %Operation{
      operationId: "PermissionController.delete",
      tags: ["Access - Permissions"],
      summary: "Delete permission",
      description:
        "Deletes a permission only when it is not assigned to a role. Requires permissions.write.",
      security: [%{"bearerAuth" => []}],
      parameters: [permission_id_parameter()],
      responses: %{
        204 => %Response{description: "Permission deleted"},
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Permission not found", "application/json", ErrorResponse),
        422 =>
          Operation.response(
            "Permission is assigned to a role",
            "application/json",
            ErrorResponse
          )
      }
    }
  end

  defp permission_id_parameter do
    Operation.parameter(:id, :path, :integer, "Permission ID",
      required: true,
      example: 12
    )
  end
end
