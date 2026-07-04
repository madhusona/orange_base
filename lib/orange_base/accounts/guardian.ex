defmodule OrangeBase.Accounts.Guardian do
  use Guardian, otp_app: :orange_base

  alias OrangeBase.Accounts

  def subject_for_token(user, _claims) do
    {:ok, to_string(user.id)}
  end

  def resource_from_claims(%{"sub" => id}) do
    {:ok, Accounts.get_user!(id)}
  rescue
    _ -> {:error, :resource_not_found}
  end
end
