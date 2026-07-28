defmodule OrangeBaseWeb.API.Modules.ModuleJSON do
  alias OrangeBase.Modules.Module

  def index(%{page: %{data: modules, meta: meta}}) do
    %{data: Enum.map(modules, &data/1), meta: meta}
  end

  def show(%{module: module}), do: %{data: data(module)}

  def data(%Module{} = m) do
    %{
      id: m.id,
      name: m.name,
      code: m.code,
      enabled: m.enabled,
      inserted_at: m.inserted_at,
      updated_at: m.updated_at
    }
  end
end
