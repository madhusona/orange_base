defmodule OrangeBaseWeb.OpenApi.Operations.UserOperation do
  alias OpenApiSpex.{Operation, Response}

  alias OrangeBaseWeb.OpenApi.Schemas.{
    UserRequest,
    UserResponse,
    UsersResponse,
    ErrorResponse
  }

  def operation(:index) do
    %Operation{
      tags: ["Users"],
      summary: "List users",
      description: "Returns paginated list of active users.",
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:q, :query, :string, "Search by email or name", required: false),
        Operation.parameter(:page, :query, :integer, "Page number", required: false),
        Operation.parameter(:page_size, :query, :integer, "Items per page", required: false)
      ],
      responses: %{
        200 => Operation.response("Users list", "application/json", UsersResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:deleted) do
    %Operation{
      tags: ["Users"],
      summary: "List deleted users",
      description: "Returns paginated list of soft-deleted users.",
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:page, :query, :integer, "Page number", required: false),
        Operation.parameter(:page_size, :query, :integer, "Items per page", required: false)
      ],
      responses: %{
        200 => Operation.response("Deleted users list", "application/json", UsersResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:show) do
    %Operation{
      tags: ["Users"],
      summary: "Show user",
      description: "Returns a single user by ID.",
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:id, :path, :integer, "User ID", required: true)
      ],
      responses: %{
        200 => Operation.response("User details", "application/json", UserResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("User not found", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:create) do
    %Operation{
      tags: ["Users"],
      summary: "Create user",
      description: "Creates a new user. Requires users.create permission.",
      security: [%{"bearerAuth" => []}],
      requestBody:
        Operation.request_body(
          "User payload",
          "application/json",
          UserRequest,
          required: true
        ),
      responses: %{
        201 => Operation.response("Created user", "application/json", UserResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        422 => Operation.response("Validation error", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:update) do
    %Operation{
      tags: ["Users"],
      summary: "Update user",
      description: "Updates an existing user. Requires users.update permission.",
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:id, :path, :integer, "User ID", required: true)
      ],
      requestBody:
        Operation.request_body(
          "User payload",
          "application/json",
          UserRequest,
          required: true
        ),
      responses: %{
        200 => Operation.response("Updated user", "application/json", UserResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("User not found", "application/json", ErrorResponse),
        422 => Operation.response("Validation error", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:delete) do
    %Operation{
      tags: ["Users"],
      summary: "Delete user",
      description: "Soft deletes a user. Requires users.delete permission.",
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:id, :path, :integer, "User ID", required: true)
      ],
      responses: %{
        204 => %Response{
          description: "User deleted successfully"
        },
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("User not found", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:restore) do
    %Operation{
      tags: ["Users"],
      summary: "Restore user",
      description: "Restores a soft-deleted user. Requires users.update permission.",
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:id, :path, :integer, "User ID", required: true)
      ],
      responses: %{
        200 => Operation.response("Restored user", "application/json", UserResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("User not found", "application/json", ErrorResponse)
      }
    }
  end
end
