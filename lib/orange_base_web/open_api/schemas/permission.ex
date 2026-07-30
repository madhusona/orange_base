defmodule OrangeBaseWeb.OpenApi.Schemas.Permission do
  require OpenApiSpex

  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "Permission",
    description: "A permission that can be granted to one or more roles.",
    type: :object,
    required: [:id, :name, :code, :module],
    properties: %{
      id: %Schema{type: :integer, example: 12},
      name: %Schema{type: :string, example: "Create Notices"},
      code: %Schema{
        type: :string,
        description: "Stable permission code checked by RequirePermission.",
        example: "notices.create"
      },
      module: %Schema{
        type: :string,
        description: "Module that owns the permission.",
        example: "notices"
      },
      inserted_at: %Schema{type: :string, format: :"date-time"},
      updated_at: %Schema{type: :string, format: :"date-time"}
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.PermissionRequest do
  require OpenApiSpex

  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "PermissionRequest",
    type: :object,
    required: [:permission],
    properties: %{
      permission: %Schema{
        type: :object,
        required: [:name, :code, :module],
        properties: %{
          name: %Schema{type: :string, example: "Approve Attendance"},
          code: %Schema{
            type: :string,
            description: "Use the format module.action.",
            pattern: "^[a-z][a-z0-9_]*\\.[a-z][a-z0-9_]*$",
            example: "attendance.approve"
          },
          module: %Schema{
            type: :string,
            pattern: "^[a-z][a-z0-9_]*$",
            example: "attendance"
          }
        }
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.PermissionResponse do
  require OpenApiSpex

  alias OrangeBaseWeb.OpenApi.Schemas.Permission

  OpenApiSpex.schema(%{
    title: "PermissionResponse",
    type: :object,
    required: [:data],
    properties: %{
      data: Permission
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.PermissionsResponse do
  require OpenApiSpex

  alias OpenApiSpex.Schema
  alias OrangeBaseWeb.OpenApi.Schemas.Permission

  OpenApiSpex.schema(%{
    title: "PermissionsResponse",
    type: :object,
    required: [:data, :meta],
    properties: %{
      data: %Schema{type: :array, items: Permission},
      meta: %Schema{
        type: :object,
        properties: %{
          page: %Schema{type: :integer, example: 1},
          page_size: %Schema{type: :integer, example: 20},
          total: %Schema{type: :integer, example: 25},
          total_pages: %Schema{type: :integer, example: 2}
        },
        additionalProperties: true
      }
    }
  })
end
