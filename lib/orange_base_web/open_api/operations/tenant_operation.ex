defmodule OrangeBaseWeb.OpenApi.Operations.TenantOperation do
  alias OpenApiSpex.{Operation, Response}

  alias OrangeBaseWeb.OpenApi.Schemas.{
    ErrorResponse,
    TenantRequest,
    TenantResponse,
    TenantsResponse
  }

  def operation(:index) do
    %Operation{
      operationId: "TenantController.index",
      tags: ["Tenants"],
      summary: "List tenants",
      description: """
      Lists tenants from the public schema.

      Required permission: `tenants.read`
      """,
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:q, :query, :string, "Search tenant name or schema name",
          required: false
        ),
        Operation.parameter(:status, :query, :string, "Filter by exact status",
          required: false,
          example: "active"
        ),
        Operation.parameter(:page, :query, :integer, "Page number", required: false),
        Operation.parameter(:page_size, :query, :integer, "Items per page", required: false)
      ],
      responses: %{
        200 => Operation.response("Tenant list", "application/json", TenantsResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Permission denied", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:show) do
    %Operation{
      operationId: "TenantController.show",
      tags: ["Tenants"],
      summary: "Show tenant",
      description: """
      Returns one tenant from the public schema.

      Required permission: `tenants.read`
      """,
      security: [%{"bearerAuth" => []}],
      parameters: [tenant_id_parameter()],
      responses: %{
        200 => Operation.response("Tenant details", "application/json", TenantResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Permission denied", "application/json", ErrorResponse),
        404 => Operation.response("Tenant not found", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:create) do
    %Operation{
      operationId: "TenantController.create",
      tags: ["Tenants"],
      summary: "Create and provision tenant",
      description: """
      Creates the public tenant record, creates the PostgreSQL schema, and runs
      all tenant migrations.

      Required permission: `tenants.create`

      The schema name must be unique and should never be changed after creation.
      """,
      security: [%{"bearerAuth" => []}],
      requestBody:
        Operation.request_body(
          "Tenant details",
          "application/json",
          TenantRequest,
          required: true
        ),
      responses: %{
        201 => Operation.response("Created tenant", "application/json", TenantResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Permission denied", "application/json", ErrorResponse),
        422 =>
          Operation.response(
            "Validation or schema-provisioning error",
            "application/json",
            ErrorResponse
          )
      }
    }
  end

  def operation(:delete) do
    %Operation{
      operationId: "TenantController.delete",
      tags: ["Tenants"],
      summary: "Permanently delete tenant",
      description: """
      Permanently deletes the tenant record and drops its PostgreSQL schema.

      Required permission: `tenants.delete`

      Safety restrictions:

      * The caller cannot delete the tenant assigned to their own user account.
      * All users must first be moved to another tenant or unassigned.
      * All tenant-schema data is permanently deleted.
      * This action cannot be restored.
      """,
      security: [%{"bearerAuth" => []}],
      parameters: [tenant_id_parameter()],
      responses: %{
        204 => %Response{description: "Tenant permanently deleted"},
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Permission denied", "application/json", ErrorResponse),
        404 => Operation.response("Tenant not found", "application/json", ErrorResponse),
        422 =>
          Operation.response(
            "Tenant cannot be deleted safely",
            "application/json",
            ErrorResponse
          )
      }
    }
  end

  defp tenant_id_parameter do
    Operation.parameter(:id, :path, :integer, "Tenant ID", required: true, example: 2)
  end
end
