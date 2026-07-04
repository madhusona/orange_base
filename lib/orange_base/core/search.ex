defmodule OrangeBase.Core.Search do
  @moduledoc "Small search helper for module list APIs."

  import Ecto.Query

  def search(query, nil, _fields), do: query
  def search(query, "", _fields), do: query

  def search(query, term, fields) when is_binary(term) and is_list(fields) do
    pattern = "%#{term}%"

    Enum.reduce(fields, query, fn field, acc ->
      from q in acc, or_where: ilike(field(q, ^field), ^pattern)
    end)
  end
end
