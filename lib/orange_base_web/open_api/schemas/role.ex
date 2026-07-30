defmodule OrangeBaseWeb.OpenApi.Schemas.Role do
  require OpenApiSpex

  alias OpenApiSpex.Schema
  alias OrangeBaseWeb.OpenApi.Schemas.Permission

  OpenApiSpex.schema(%{
    title: "Role",
    description: "A named collection of permissions assignable to users.",
    type: :object,
    required: [:id, :name, :code],
    properties: %{
      id: %Schema{type: :integer, example: 4},
      name: %Schema{type: :string, example: "Notices Manager"},
      code: %Schema{
        type: :string,
        description: "Stable lowercase role code.",
        example: "notices_manager"
      },
      permissions: %Schema{
        type: :array,
        items: Permission,
        description: "Permissions currently granted to the role."
      },
      inserted_at: %Schema{type: :string, format: :"date-time"},
      updated_at: %Schema{type: :string, format: :"date-time"}
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.RoleRequest do
  require OpenApiSpex

  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "RoleRequest",
    type: :object,
    required: [:role],
    properties: %{
      role: %Schema{
        type: :object,
        required: [:name, :code],
        properties: %{
          name: %Schema{type: :string, example: "Attendance Manager"},
          code: %Schema{
            type: :string,
            pattern: "^[a-z][a-z0-9_]*$",
            example: "attendance_manager"
          }
        }
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.RolePermissionsRequest do
  require OpenApiSpex

  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "RolePermissionsRequest",
    description:
      "Replaces the complete permission set for a role. Send an empty list to remove all permissions.",
    type: :object,
    required: [:permission_ids],
    properties: %{
      permission_ids: %Schema{
        type: :array,
        uniqueItems: true,
        items: %Schema{type: :integer},
        example: [1, 2, 5]
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.RoleResponse do
  require OpenApiSpex

  alias OrangeBaseWeb.OpenApi.Schemas.Role

  OpenApiSpex.schema(%{
    title: "RoleResponse",
    type: :object,
    required: [:data],
    properties: %{
      data: Role
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.RolesResponse do
  require OpenApiSpex

  alias OpenApiSpex.Schema
  alias OrangeBaseWeb.OpenApi.Schemas.Role

  OpenApiSpex.schema(%{
    title: "RolesResponse",
    type: :object,
    required: [:data, :meta],
    properties: %{
      data: %Schema{type: :array, items: Role},
      meta: %Schema{
        type: :object,
        properties: %{
          page: %Schema{type: :integer, example: 1},
          page_size: %Schema{type: :integer, example: 20},
          total: %Schema{type: :integer, example: 8},
          total_pages: %Schema{type: :integer, example: 1}
        },
        additionalProperties: true
      }
    }
  })
end
