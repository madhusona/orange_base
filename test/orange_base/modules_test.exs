defmodule OrangeBase.ModulesTest do
  use OrangeBase.DataCase, async: true

  alias OrangeBase.Modules

  import OrangeBase.ManagementFixtures

  setup do
    %{actor: user_fixture()}
  end

  test "enable / disable flips the flag and is reflected by enabled?/1", %{actor: actor} do
    module = module_fixture(%{enabled: false})
    refute Modules.enabled?(module.code)

    {:ok, enabled} = Modules.enable_module(module, actor)
    assert enabled.enabled
    assert Modules.enabled?(module.code)

    {:ok, disabled} = Modules.disable_module(enabled, actor)
    refute disabled.enabled
    refute Modules.enabled?(module.code)
  end

  test "feature flags upsert and read back", %{actor: actor} do
    code = "module_x"

    {:ok, _} =
      Modules.set_feature_flag(
        %{"module_code" => code, "feature_key" => "beta", "enabled" => true},
        actor
      )

    assert Modules.feature_enabled?(code, "beta")

    {:ok, _} =
      Modules.set_feature_flag(
        %{"module_code" => code, "feature_key" => "beta", "enabled" => false},
        actor
      )

    refute Modules.feature_enabled?(code, "beta")
    assert length(Modules.list_feature_flags(code)) == 1
  end
end
