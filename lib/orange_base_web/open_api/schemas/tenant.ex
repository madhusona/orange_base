defmodule OrangeBaseWeb.OpenApi.Schemas.Tenant do
  require OpenApiSpex

  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "Tenant",
    description:
      "An OrangeBase tenant registered in the public schema with its own PostgreSQL schema.",
    type: :object,
    required: [:id, :name, :schema_name, :status],
    properties: %{
      id: %Schema{type: :integer, example: 2},
      name: %Schema{type: :string, example: "Sri Eshwar College of Engineering"},
      schema_name: %Schema{
        type: :string,
        description:
          "Immutable PostgreSQL schema name. Lowercase letters, digits, and underscore; must begin with a letter.",
        pattern: "^[a-z][a-z0-9_]{1,48}$",
        example: "school_2"
      },
      status: %Schema{
        type: :string,
        description: "Tenant operational status.",
        example: "active"
      },
      inserted_at: %Schema{
        type: :string,
        format: :"date-time",
        example: "2026-07-30T09:00:00Z"
      },
      updated_at: %Schema{
        type: :string,
        format: :"date-time",
        example: "2026-07-30T09:00:00Z"
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.TenantRequest do
  require OpenApiSpex

  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "TenantRequest",
    description: "Creates a public tenant record, a PostgreSQL schema, and all tenant tables.",
    type: :object,
    required: [:tenant],
    properties: %{
      tenant: %Schema{
        type: :object,
        required: [:name, :schema_name],
        properties: %{
          name: %Schema{
            type: :string,
            minLength: 2,
            maxLength: 150,
            example: "Sri Eshwar College of Engineering"
          },
          schema_name: %Schema{
            type: :string,
            minLength: 2,
            maxLength: 49,
            pattern: "^[a-z][a-z0-9_]{1,48}$",
            example: "school_2"
          },
          status: %Schema{
            type: :string,
            default: "active",
            example: "active"
          }
        }
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.TenantResponse do
  require OpenApiSpex

  alias OrangeBaseWeb.OpenApi.Schemas.Tenant

  OpenApiSpex.schema(%{
    title: "TenantResponse",
    type: :object,
    required: [:data],
    properties: %{
      data: Tenant
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.TenantsResponse do
  require OpenApiSpex

  alias OpenApiSpex.Schema
  alias OrangeBaseWeb.OpenApi.Schemas.Tenant

  OpenApiSpex.schema(%{
    title: "TenantsResponse",
    description: "Paginated global tenant list.",
    type: :object,
    required: [:data, :meta],
    properties: %{
      data: %Schema{type: :array, items: Tenant},
      meta: %Schema{
        type: :object,
        properties: %{
          page: %Schema{type: :integer, example: 1},
          page_size: %Schema{type: :integer, example: 20},
          total: %Schema{type: :integer, example: 3},
          total_pages: %Schema{type: :integer, example: 1}
        },
        additionalProperties: true
      }
    }
  })
end
