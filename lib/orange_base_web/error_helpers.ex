defmodule OrangeBaseWeb.ErrorHelpers do
  @moduledoc """
  Helpers to display form errors in LiveView templates.
  """

  

  @doc """
  Generates a span tag with the error message(s) for a given form field.
  """
  def error_tag(form, field) do
    Enum.map(Keyword.get_values(form.errors, field), fn {msg, _opts} ->
      Phoenix.LiveView.Helpers.tag(:span, class: "text-red-600 text-sm") do
        msg
      end
    end)
  end
end