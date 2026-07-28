defmodule OrangeBaseWeb.OpenApi.Operations.SessionOperation do
  alias OpenApiSpex.{Operation, Response}

  alias OrangeBaseWeb.OpenApi.Schemas.{
    LoginRequest,
    LoginResponse,
    TokenResponse,
    ErrorResponse
  }

  def operation(:create) do
    %Operation{
      tags: ["Authentication"],
      summary: "Login",
      description: "Login with email and password. Returns JWT Bearer token.",
      security: [],
      requestBody:
        Operation.request_body(
          "Login credentials",
          "application/json",
          LoginRequest,
          required: true
        ),
      responses: %{
        200 => Operation.response("Login successful", "application/json", LoginResponse),
        401 => Operation.response("Invalid email or password", "application/json", ErrorResponse)
      }
    }
  end

  def operation(:refresh) do
    %Operation{
      tags: ["Authentication"],
      summary: "Refresh token",
      description: "Refreshes the access token.",
      security: [],
      responses: %{
        200 =>
          Operation.response("Token refreshed successfully", "application/json", TokenResponse),
        401 =>
          Operation.response(
            "Invalid or expired refresh token",
            "application/json",
            ErrorResponse
          )
      }
    }
  end

  def operation(:logout) do
    %Operation{
      tags: ["Authentication"],
      summary: "Logout",
      description: "Logs out the authenticated user.",
      security: [%{"bearerAuth" => []}],
      responses: %{
        204 => %Response{
          description: "Logged out successfully"
        },
        401 => Operation.response("Unauthorized", "application/json", ErrorResponse)
      }
    }
  end
end
