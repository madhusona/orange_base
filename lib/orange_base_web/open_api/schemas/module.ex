defmodule OrangeBaseWeb.OpenApi.Schemas.Module do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "Module",
    description: "An OrangeBase module registered in the public schema.",
    type: :object,
    required: [:id, :name, :code, :enabled],
    properties: %{
      id: %Schema{type: :integer, example: 7},
      name: %Schema{type: :string, example: "Vehicle Tracker"},
      code: %Schema{type: :string, example: "vehicle_tracker"},
      enabled: %Schema{
        type: :boolean,
        description:
          "Global module state. The module must be globally enabled before a tenant can use it.",
        example: true
      },
      inserted_at: %Schema{
        type: :string,
        format: :"date-time",
        example: "2026-07-26T10:00:00Z"
      },
      updated_at: %Schema{
        type: :string,
        format: :"date-time",
        example: "2026-07-26T10:15:00Z"
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.ModuleRequest do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "ModuleRequest",
    description: "Payload used to register or update an OrangeBase module.",
    type: :object,
    required: [:module],
    properties: %{
      module: %Schema{
        type: :object,
        properties: %{
          name: %Schema{
            type: :string,
            minLength: 2,
            maxLength: 150,
            example: "Vehicle Tracker"
          },
          code: %Schema{
            type: :string,
            minLength: 2,
            maxLength: 100,
            pattern: "^[a-z][a-z0-9_]*$",
            example: "vehicle_tracker"
          },
          enabled: %Schema{
            type: :boolean,
            default: false,
            example: true
          }
        }
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.ModuleResponse do
  require OpenApiSpex
  alias OrangeBaseWeb.OpenApi.Schemas.Module

  OpenApiSpex.schema(%{
    title: "ModuleResponse",
    description: "Single registered module response.",
    type: :object,
    required: [:data],
    properties: %{
      data: Module
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.ModulesResponse do
  require OpenApiSpex
  alias OpenApiSpex.Schema
  alias OrangeBaseWeb.OpenApi.Schemas.Module

  OpenApiSpex.schema(%{
    title: "ModulesResponse",
    description: "Paginated list of registered modules.",
    type: :object,
    required: [:data, :meta],
    properties: %{
      data: %Schema{type: :array, items: Module},
      meta: %Schema{
        type: :object,
        properties: %{
          page: %Schema{type: :integer, example: 1},
          page_size: %Schema{type: :integer, example: 20},
          total: %Schema{type: :integer, example: 5},
          total_pages: %Schema{type: :integer, example: 1}
        },
        additionalProperties: true
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.TenantModuleState do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "TenantModuleState",
    description: "The state of one module for the tenant associated with the authenticated user.",
    type: :object,
    required: [:tenant_id, :module_id, :enabled],
    properties: %{
      tenant_id: %Schema{
        type: :integer,
        description: "Tenant ID taken from the authenticated user's tenant_id.",
        example: 2
      },
      module_id: %Schema{
        type: :integer,
        description: "Registered module ID.",
        example: 7
      },
      enabled: %Schema{
        type: :boolean,
        description: "Whether the module is enabled for this tenant.",
        example: true
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.TenantModuleResponse do
  require OpenApiSpex
  alias OrangeBaseWeb.OpenApi.Schemas.TenantModuleState

  OpenApiSpex.schema(%{
    title: "TenantModuleResponse",
    description: "Tenant-specific module enable or disable response.",
    type: :object,
    required: [:data],
    properties: %{
      data: TenantModuleState
    }
  })
end
