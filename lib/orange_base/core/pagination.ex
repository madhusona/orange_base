defmodule OrangeBase.Core.Pagination do
  import Ecto.Query

  alias OrangeBase.Repo

  def paginate(query, params \\ %{}) do
    page =
      params
      |> Map.get("page", 1)
      |> to_int(1)

    page_size =
      params
      |> Map.get("page_size", 20)
      |> to_int(20)

    page = max(page, 1)
    page_size = min(max(page_size, 1), 100)

    total =
      query
      |> exclude(:order_by)
      |> Repo.aggregate(:count, :id)

    data =
      query
      |> limit(^page_size)
      |> offset(^((page - 1) * page_size))
      |> Repo.all()

    %{
      data: data,
      meta: %{
        page: page,
        page_size: page_size,
        total: total,
        total_pages: ceil(total / page_size)
      }
    }
  end

  defp to_int(value, _default) when is_integer(value), do: value

  defp to_int(value, default) when is_binary(value) do
    case Integer.parse(value) do
      {int, _} -> int
      _ -> default
    end
  end

  defp to_int(_, default), do: default
end
