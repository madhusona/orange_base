defmodule OrangeBaseWeb.OpenApi.Operations.RoleOperation do
  alias OpenApiSpex.{Operation, Response}

  alias OrangeBaseWeb.OpenApi.Schemas.{
    ErrorResponse,
    RolePermissionsRequest,
    RoleRequest,
    RoleResponse,
    RolesResponse
  }

  def operation(:index) do
    %Operation{
      operationId: "RoleController.index",
      tags: ["Access - Roles"],
      summary: "List roles",
      description: "Lists roles available for assignment to users. Requires roles.read.",
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:q, :query, :string, "Search by role name or code", required: false),
        Operation.parameter(:page, :query, :integer, "Page number", required: false),
        Operation.parameter(:page_size, :query, :integer, "Items per page", required: false)
      ],
      responses: %{
        200 => Operation.response("Roles list", "application/json", RolesResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:show) do
    %Operation{
      operationId: "RoleController.show",
      tags: ["Access - Roles"],
      summary: "Show role and permissions",
      description: "Returns one role and its complete permission list. Requires roles.read.",
      security: [%{"bearerAuth" => []}],
      parameters: [role_id_parameter()],
      responses: %{
        200 => Operation.response("Role details", "application/json", RoleResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Role not found", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:create) do
    %Operation{
      operationId: "RoleController.create",
      tags: ["Access - Roles"],
      summary: "Create role",
      description:
        "Creates an empty role. Add permissions with PUT /api/roles/{id}/permissions. Requires roles.write.",
      security: [%{"bearerAuth" => []}],
      requestBody:
        Operation.request_body("Role payload", "application/json", RoleRequest, required: true),
      responses: %{
        201 => Operation.response("Created role", "application/json", RoleResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        422 => Operation.response("Validation error", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:update) do
    %Operation{
      operationId: "RoleController.update",
      tags: ["Access - Roles"],
      summary: "Update role",
      description: "Updates a role name or code. Requires roles.write.",
      security: [%{"bearerAuth" => []}],
      parameters: [role_id_parameter()],
      requestBody:
        Operation.request_body("Role payload", "application/json", RoleRequest, required: true),
      responses: %{
        200 => Operation.response("Updated role", "application/json", RoleResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Role not found", "application/json", ErrorResponse),
        422 => Operation.response("Validation error", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:delete) do
    %Operation{
      operationId: "RoleController.delete",
      tags: ["Access - Roles"],
      summary: "Delete role",
      description:
        "Deletes a role only when it is not assigned to any user. Requires roles.write.",
      security: [%{"bearerAuth" => []}],
      parameters: [role_id_parameter()],
      responses: %{
        204 => %Response{description: "Role deleted"},
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Role not found", "application/json", ErrorResponse),
        422 => Operation.response("Role is assigned to a user", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:set_permissions) do
    %Operation{
      operationId: "RoleController.setPermissions",
      tags: ["Access - Assignment"],
      summary: "Set permissions for a role",
      description: """
      Replaces the complete permission set for a role. Requires roles.write.

      Use GET /api/permissions to obtain permission IDs. This endpoint assigns
      permissions to the role, not directly to an individual user.
      """,
      security: [%{"bearerAuth" => []}],
      parameters: [role_id_parameter()],
      requestBody:
        Operation.request_body(
          "Complete permission ID list",
          "application/json",
          RolePermissionsRequest,
          required: true
        ),
      responses: %{
        200 =>
          Operation.response("Role with updated permissions", "application/json", RoleResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 =>
          Operation.response("Role or permission not found", "application/json", ErrorResponse),
        422 => Operation.response("Invalid permission IDs", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:assign_user) do
    %Operation{
      operationId: "RoleController.assignUser",
      tags: ["Access - Assignment"],
      summary: "Assign role to user",
      description: """
      Assigns a role to a user. The user immediately receives all permissions
      attached to that role. Repeating the request is safe. Requires roles.write.
      """,
      security: [%{"bearerAuth" => []}],
      parameters: [role_id_parameter(), user_id_parameter()],
      responses: %{
        204 => %Response{description: "Role assigned to user"},
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Role or user not found", "application/json", ErrorResponse),
        422 => Operation.response("Unable to assign role", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:remove_user) do
    %Operation{
      operationId: "RoleController.removeUser",
      tags: ["Access - Assignment"],
      summary: "Remove role from user",
      description:
        "Removes a role and its effective permissions from a user. Requires roles.write.",
      security: [%{"bearerAuth" => []}],
      parameters: [role_id_parameter(), user_id_parameter()],
      responses: %{
        204 => %Response{description: "Role removed from user"},
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Role or user not found", "application/json", ErrorResponse)
      }
    }
  end

  defp role_id_parameter do
    Operation.parameter(:id, :path, :integer, "Role ID", required: true, example: 4)
  end

  defp user_id_parameter do
    Operation.parameter(:user_id, :path, :integer, "User ID",
      required: true,
      example: 10
    )
  end
end
