defmodule OrangeBaseWeb.API.SessionController do
  use OrangeBaseWeb, :controller

  alias OrangeBase.Accounts
  alias OrangeBase.Accounts.Guardian

  def create(conn, %{"email" => email, "password" => password}) do
    if user = Accounts.get_user_by_email_and_password(email, password) do
      {:ok, token, _claims} = Guardian.encode_and_sign(user)

      json(conn, %{
        access_token: token,
        token_type: "Bearer",
        user: %{
          id: user.id,
          email: user.email
        }
      })
    else
      conn
      |> put_status(:unauthorized)
      |> json(%{error: "Invalid email or password"})
    end
  end
end
