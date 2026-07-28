defmodule OrangeBaseWeb.OpenApi.Operations.ModuleOperation do
  alias OpenApiSpex.Operation

  alias OrangeBaseWeb.OpenApi.Schemas.{
    ModuleRequest,
    ModuleResponse,
    ModulesResponse,
    TenantModuleResponse,
    ErrorResponse
  }

  def operation(:index) do
    %Operation{
      operationId: "ModuleController.index",
      tags: ["Modules"],
      summary: "List modules",
      description:
        "Lists registered OrangeBase modules. Use a returned module ID to enable or disable it for the current tenant.",
      security: [%{"bearerAuth" => []}],
      parameters: [
        Operation.parameter(:q, :query, :string, "Search by module name or code", required: false),
        Operation.parameter(:page, :query, :integer, "Page number", required: false),
        Operation.parameter(:page_size, :query, :integer, "Items per page", required: false)
      ],
      responses: %{
        200 => Operation.response("Modules list", "application/json", ModulesResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:show) do
    %Operation{
      operationId: "ModuleController.show",
      tags: ["Modules"],
      summary: "Show module",
      description: "Returns one registered OrangeBase module.",
      security: [%{"bearerAuth" => []}],
      parameters: [module_id_parameter()],
      responses: %{
        200 => Operation.response("Module details", "application/json", ModuleResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Module not found", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:create) do
    %Operation{
      operationId: "ModuleController.create",
      tags: ["Modules"],
      summary: "Register module",
      description: "Registers a new OrangeBase module.",
      security: [%{"bearerAuth" => []}],
      requestBody:
        Operation.request_body(
          "Module payload",
          "application/json",
          ModuleRequest,
          required: true
        ),
      responses: %{
        201 => Operation.response("Created module", "application/json", ModuleResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        422 => Operation.response("Validation error", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:update) do
    %Operation{
      operationId: "ModuleController.update",
      tags: ["Modules"],
      summary: "Update module",
      description: "Updates a registered OrangeBase module.",
      security: [%{"bearerAuth" => []}],
      parameters: [module_id_parameter()],
      requestBody:
        Operation.request_body(
          "Module payload",
          "application/json",
          ModuleRequest,
          required: true
        ),
      responses: %{
        200 => Operation.response("Updated module", "application/json", ModuleResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Module not found", "application/json", ErrorResponse),
        422 => Operation.response("Validation error", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:enable) do
    global_toggle_operation(
      "ModuleController.enable",
      "Enable module globally",
      "Globally enables the selected module."
    )
  end

  def operation(:disable) do
    global_toggle_operation(
      "ModuleController.disable",
      "Disable module globally",
      "Globally disables the selected module."
    )
  end

  def operation(:enable_for_tenant) do
    tenant_toggle_operation(
      "ModuleController.enableForTenant",
      "Enable module for current tenant",
      """
      Enables the selected module for the authenticated user's tenant.

      The tenant ID is obtained from `conn.assigns.current_user.tenant_id`.
      No request body is required.
      """,
      "Module enabled for tenant"
    )
  end

  def operation(:disable_for_tenant) do
    tenant_toggle_operation(
      "ModuleController.disableForTenant",
      "Disable module for current tenant",
      """
      Disables the selected module for the authenticated user's tenant.

      The tenant ID is obtained from `conn.assigns.current_user.tenant_id`.
      No request body is required.
      """,
      "Module disabled for tenant"
    )
  end

  defp global_toggle_operation(operation_id, summary, description) do
    %Operation{
      operationId: operation_id,
      tags: ["Modules"],
      summary: summary,
      description: description,
      security: [%{"bearerAuth" => []}],
      parameters: [module_id_parameter()],
      responses: %{
        200 => Operation.response("Updated module", "application/json", ModuleResponse),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Module not found", "application/json", ErrorResponse),
        422 => Operation.response("Unable to update module", "application/json", ErrorResponse)
      }
    }
  end

  defp tenant_toggle_operation(operation_id, summary, description, success_description) do
    %Operation{
      operationId: operation_id,
      tags: ["Modules"],
      summary: summary,
      description: description,
      security: [%{"bearerAuth" => []}],
      parameters: [module_id_parameter()],
      responses: %{
        200 =>
          Operation.response(
            success_description,
            "application/json",
            TenantModuleResponse
          ),
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse),
        403 => Operation.response("Forbidden", "application/json", ErrorResponse),
        404 => Operation.response("Module not found", "application/json", ErrorResponse),
        422 =>
          Operation.response(
            "Unable to update tenant module",
            "application/json",
            ErrorResponse
          )
      }
    }
  end

  defp module_id_parameter do
    Operation.parameter(
      :id,
      :path,
      :integer,
      "Registered module ID",
      required: true,
      example: 7
    )
  end
end
