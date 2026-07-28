defmodule OrangeBaseWeb.OpenApi.Schemas.Notice do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "Notice",
    description: "Notice details",
    type: :object,
    properties: %{
      id: %Schema{
        type: :integer,
        example: 1
      },
      title: %Schema{
        type: :string,
        minLength: 2,
        maxLength: 150,
        example: "Holiday Notice"
      },
      description: %Schema{
        type: :string,
        maxLength: 5_000,
        example: "The office will remain closed tomorrow."
      },
      inserted_at: %Schema{
        type: :string,
        format: :"date-time",
        example: "2026-07-04T10:00:00Z"
      },
      updated_at: %Schema{
        type: :string,
        format: :"date-time",
        example: "2026-07-04T10:10:00Z"
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.NoticeRequest do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "NoticeRequest",
    description: "Request body for creating or updating a notice",
    type: :object,
    required: [:notice],
    properties: %{
      notice: %Schema{
        type: :object,
        required: [:title, :description],
        properties: %{
          title: %Schema{
            type: :string,
            minLength: 2,
            maxLength: 150,
            example: "Holiday Notice"
          },
          description: %Schema{
            type: :string,
            maxLength: 5_000,
            example: "The office will remain closed tomorrow."
          }
        }
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.NoticeResponse do
  require OpenApiSpex
  alias OpenApiSpex.Schema
  alias OrangeBaseWeb.OpenApi.Schemas.Notice

  OpenApiSpex.schema(%{
    title: "NoticeResponse",
    description: "Single notice response",
    type: :object,
    properties: %{
      data: Notice
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.NoticesResponse do
  require OpenApiSpex
  alias OpenApiSpex.Schema
  alias OrangeBaseWeb.OpenApi.Schemas.Notice

  OpenApiSpex.schema(%{
    title: "NoticesResponse",
    description: "List of notices",
    type: :object,
    properties: %{
      data: %Schema{
        type: :array,
        items: Notice
      }
    }
  })
end
