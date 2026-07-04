defmodule OrangeBase.Core.PaginationTest do
  use ExUnit.Case, async: true

  alias OrangeBase.Core.Pagination

  test "module exists" do
    assert function_exported?(Pagination, :paginate, 2)
  end
end
