defmodule OrangeBase.LanguageCoach.Providers.OpenAI.Tutor do
  @behaviour OrangeBase.LanguageCoach.Providers.Tutor
  alias OrangeBase.LanguageCoach.Providers.OpenAI.Client

  @schema %{
    type: "object",
    additionalProperties: false,
    required: [
      "result",
      "corrected_sentence",
      "simple_explanation",
      "encouragement",
      "next_question",
      "grammar_score",
      "vocabulary_score",
      "fluency_score",
      "relevance_score",
      "detected_errors"
    ],
    properties: %{
      result: %{type: "string", enum: ["correct", "needs_improvement", "unclear"]},
      corrected_sentence: %{type: ["string", "null"]},
      simple_explanation: %{type: ["string", "null"]},
      encouragement: %{type: "string"},
      next_question: %{type: "string"},
      grammar_score: %{type: "integer", minimum: 0, maximum: 100},
      vocabulary_score: %{type: "integer", minimum: 0, maximum: 100},
      fluency_score: %{type: "integer", minimum: 0, maximum: 100},
      relevance_score: %{type: "integer", minimum: 0, maximum: 100},
      detected_errors: %{type: "array", items: %{type: "object", additionalProperties: true}}
    }
  }

  @impl true
  def evaluate(input, opts) do
    body = %{
      model: opts.model,
      instructions: input.system_instruction,
      input: """
      Learner age group: #{input.age_group}
      English level: #{input.english_level}
      Conversation question: #{input.current_question || "Free conversation"}
      Learner transcript: #{input.transcript}

      Evaluate kindly. Use simple English. Never shame the child. Keep the correction short.
      """,
      text: %{
        format: %{
          type: "json_schema",
          name: "kids_english_feedback",
          strict: true,
          schema: @schema
        }
      }
    }

    with {:ok, %{body: response, request_id: request_id}} <- Client.post_json("/responses", body),
         {:ok, output_text} <- extract_output_text(response),
         {:ok, decoded} <- Jason.decode(output_text) do
      {:ok, %{feedback: decoded, request_id: request_id}}
    end
  end

  defp extract_output_text(%{"output_text" => text}) when is_binary(text), do: {:ok, text}

  defp extract_output_text(%{"output" => output}) do
    text =
      for %{"content" => contents} <- output,
          %{"type" => "output_text", "text" => text} <- contents,
          do: text

    case text do
      [first | _] -> {:ok, first}
      [] -> {:error, :missing_output_text}
    end
  end

  defp extract_output_text(_), do: {:error, :missing_output_text}
end
