defmodule OrangeBaseWeb.ApiSpec do
  alias OpenApiSpex.{
    Components,
    Info,
    OpenApi,
    Paths,
    SecurityScheme,
    Server
  }

  alias OrangeBaseWeb.Router

  @behaviour OpenApiSpex.OpenApi

  @impl OpenApiSpex.OpenApi
  def spec do
    %OpenApi{
      servers: [
        Server.from_endpoint(OrangeBaseWeb.Endpoint)
      ],
      info: %Info{
        title: "OrangeBase API",
        version: "1.0.0",
        description: """
        OrangeBase REST API documentation.

        Use /api/login to get a Bearer token, then click Authorize in Swagger UI.
        """
      },
      components: %Components{
        securitySchemes: %{
          "bearerAuth" => %SecurityScheme{
            type: "http",
            scheme: "bearer",
            bearerFormat: "JWT"
          }
        }
      },
      security: [%{"bearerAuth" => []}],
      paths: Paths.from_router(Router)
    }
    |> OpenApiSpex.resolve_schema_modules()
  end
end
