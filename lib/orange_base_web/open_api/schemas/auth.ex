defmodule OrangeBaseWeb.OpenApi.Schemas.LoginRequest do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "LoginRequest",
    type: :object,
    required: [:email, :password],
    properties: %{
      email: %Schema{
        type: :string,
        format: :email,
        example: "admin@example.com"
      },
      password: %Schema{
        type: :string,
        example: "your-password"
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.LoginResponse do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "LoginResponse",
    type: :object,
    properties: %{
      access_token: %Schema{
        type: :string,
        example: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
      },
      token_type: %Schema{
        type: :string,
        example: "Bearer"
      },
      user: %Schema{
        type: :object,
        properties: %{
          id: %Schema{
            type: :integer,
            example: 1
          },
          email: %Schema{
            type: :string,
            example: "admin@example.com"
          }
        }
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.TokenResponse do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "TokenResponse",
    type: :object,
    properties: %{
      access_token: %Schema{
        type: :string,
        example: "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
      },
      token_type: %Schema{
        type: :string,
        example: "Bearer"
      }
    }
  })
end
