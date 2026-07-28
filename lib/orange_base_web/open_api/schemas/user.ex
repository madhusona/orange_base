defmodule OrangeBaseWeb.OpenApi.Schemas.User do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "User",
    type: :object,
    properties: %{
      id: %Schema{
        type: :integer,
        example: 1
      },
      email: %Schema{
        type: :string,
        format: :email,
        example: "user@example.com"
      },
      name: %Schema{
        type: :string,
        nullable: true,
        example: "Admin User"
      },
      status: %Schema{
        type: :string,
        enum: ["active", "suspended"],
        example: "active"
      },
      confirmed_at: %Schema{
        type: :string,
        format: :"date-time",
        nullable: true
      },
      deleted_at: %Schema{
        type: :string,
        format: :"date-time",
        nullable: true
      },
      purge_after: %Schema{
        type: :string,
        format: :"date-time",
        nullable: true
      },
      inserted_at: %Schema{
        type: :string,
        format: :"date-time"
      },
      updated_at: %Schema{
        type: :string,
        format: :"date-time"
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.UserRequest do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "UserRequest",
    type: :object,
    required: [:user],
    properties: %{
      user: %Schema{
        type: :object,
        required: [:email],
        properties: %{
          email: %Schema{
            type: :string,
            format: :email,
            maxLength: 160,
            example: "newuser@example.com"
          },
          name: %Schema{
            type: :string,
            example: "New User"
          },
          status: %Schema{
            type: :string,
            enum: ["active", "suspended"],
            example: "active"
          },
          password: %Schema{
            type: :string,
            minLength: 12,
            maxLength: 72,
            example: "strong-password-123"
          },
          tenant_id: %Schema{
            type: :integer,
            nullable: true,
            example: 1
          }
        }
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.UserResponse do
  require OpenApiSpex
  alias OrangeBaseWeb.OpenApi.Schemas.User

  OpenApiSpex.schema(%{
    title: "UserResponse",
    type: :object,
    properties: %{
      data: User
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.UsersResponse do
  require OpenApiSpex
  alias OpenApiSpex.Schema
  alias OrangeBaseWeb.OpenApi.Schemas.User

  OpenApiSpex.schema(%{
    title: "UsersResponse",
    type: :object,
    properties: %{
      data: %Schema{
        type: :array,
        items: User
      },
      meta: %Schema{
        type: :object,
        properties: %{
          page: %Schema{type: :integer, example: 1},
          page_size: %Schema{type: :integer, example: 20},
          total: %Schema{type: :integer, example: 100},
          total_pages: %Schema{type: :integer, example: 5}
        },
        additionalProperties: true
      }
    }
  })
end
