defmodule OrangeBaseWeb.OpenApi.Schemas.LanguageCoachSettings do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "LanguageCoachSettings",
    type: :object,
    properties: %{
      id: %Schema{type: :integer},
      stt_provider: %Schema{type: :string, example: "openai"},
      stt_model: %Schema{type: :string, example: "gpt-4o-mini-transcribe"},
      tutor_provider: %Schema{type: :string, example: "openai"},
      tutor_model: %Schema{type: :string, example: "gpt-4.1-mini"},
      tts_provider: %Schema{type: :string, example: "openai"},
      tts_model: %Schema{type: :string, example: "gpt-4o-mini-tts"},
      tts_voice: %Schema{type: :string, example: "marin"},
      fallback_enabled: %Schema{type: :boolean},
      configuration_version: %Schema{type: :integer}
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.LanguageCoachSettingsRequest do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "LanguageCoachSettingsRequest",
    type: :object,
    required: [:settings],
    properties: %{settings: %Schema{type: :object, additionalProperties: true}}
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.LanguageCoachSettingsResponse do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "LanguageCoachSettingsResponse",
    type: :object,
    properties: %{data: OrangeBaseWeb.OpenApi.Schemas.LanguageCoachSettings}
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.LanguageCoachLearnerRequest do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "LanguageCoachLearnerRequest",
    type: :object,
    required: [:learner],
    properties: %{
      learner: %Schema{
        type: :object,
        required: [:user_id, :display_name, :age_group],
        properties: %{
          user_id: %Schema{type: :integer},
          display_name: %Schema{type: :string},
          age_group: %Schema{type: :string, example: "8_to_10"},
          native_language: %Schema{type: :string, example: "ta"},
          english_level: %Schema{type: :string, example: "beginner"},
          preferred_voice: %Schema{type: :string, example: "marin"}
        }
      }
    }
  })
end

defmodule OrangeBaseWeb.OpenApi.Schemas.LanguageCoachSessionRequest do
  require OpenApiSpex
  alias OpenApiSpex.Schema

  OpenApiSpex.schema(%{
    title: "LanguageCoachSessionRequest",
    type: :object,
    required: [:session],
    properties: %{
      session: %Schema{
        type: :object,
        required: [:learner_id],
        properties: %{
          learner_id: %Schema{type: :integer},
          programme_code: %Schema{type: :string, example: "kids_spoken_english"},
          metadata: %Schema{type: :object, additionalProperties: true}
        }
      }
    }
  })
end
