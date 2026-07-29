defmodule OrangeBase.LanguageCoach do
  import Ecto.Query, warn: false

  alias OrangeBase.{Attachments, Repo}
  alias OrangeBase.LanguageCoach.{Learner, Programme, Session, Settings, Turn}
  alias OrangeBase.LanguageCoach.Workers.ProcessTurnWorker

  def get_or_create_settings(current_user) do
    prefix = tenant_prefix!()

    case Repo.one(from(s in Settings, limit: 1), prefix: prefix) do
      nil ->
        %Settings{}
        |> Settings.changeset(%{
          created_by_id: current_user.id,
          updated_by_id: current_user.id
        })
        |> Repo.insert(prefix: prefix)

      settings ->
        {:ok, settings}
    end
  end

  def current_settings! do
    prefix = tenant_prefix!()

    Repo.one(from(s in Settings, limit: 1), prefix: prefix) ||
      raise "Language Coach settings are not initialised"
  end

  def update_settings(%Settings{} = settings, attrs, current_user) do
    prefix = tenant_prefix!()
    attrs = Map.put(attrs, "updated_by_id", current_user.id)

    settings
    |> Settings.changeset(attrs)
    |> Ecto.Changeset.put_change(
      :configuration_version,
      settings.configuration_version + 1
    )
    |> Repo.update(prefix: prefix)
  end

  def list_learners do
    prefix = tenant_prefix!()

    Repo.all(
      from(l in Learner,
        where: is_nil(l.deleted_at),
        order_by: [asc: l.display_name]
      ),
      prefix: prefix
    )
  end

  def get_learner!(id) do
    Repo.get!(Learner, id, prefix: tenant_prefix!())
  end

  def create_learner(attrs, user) do
    prefix = tenant_prefix!()

    attrs =
      attrs
      |> Map.put("created_by_id", user.id)
      |> Map.put("updated_by_id", user.id)

    %Learner{}
    |> Learner.changeset(attrs)
    |> Repo.insert(prefix: prefix)
  end

  def list_programmes do
    prefix = tenant_prefix!()

    Repo.all(
      from(p in Programme,
        where: p.is_active,
        order_by: [asc: p.name]
      ),
      prefix: prefix
    )
  end

  def get_programme_by_code!(code) do
    Repo.get_by!(
      Programme,
      [code: code, is_active: true],
      prefix: tenant_prefix!()
    )
  end

  def create_session(attrs, user) do
    prefix = tenant_prefix!()
    programme = get_programme_by_code!(attrs["programme_code"] || "kids_spoken_english")

    session_attrs = %{
      learner_id: attrs["learner_id"],
      programme_id: programme.id,
      started_at: DateTime.utc_now() |> DateTime.truncate(:second),
      created_by_id: user.id,
      metadata: attrs["metadata"] || %{}
    }

    %Session{}
    |> Session.changeset(session_attrs)
    |> Repo.insert(prefix: prefix)
  end

  def get_session!(id) do
    prefix = tenant_prefix!()

    Session
    |> Repo.get!(id, prefix: prefix)
    |> Repo.preload([:learner, :programme], prefix: prefix)
  end

  def get_turn!(id) do
    Repo.get!(Turn, id, prefix: tenant_prefix!())
  end

  def create_turn(%Session{} = session, %Plug.Upload{} = upload, attrs, current_user) do
    settings = current_settings!()

    if session.status != "active" do
      {:error, :session_not_active}
    else
      do_create_turn(session, upload, attrs, current_user, settings)
    end
  end

  defp do_create_turn(session, upload, attrs, current_user, settings) do
    prefix = tenant_prefix!()

    with {:ok, binary} <- File.read(upload.path),
         :ok <- validate_audio(binary, upload.content_type),
         {:ok, attachment} <-
           Attachments.attach(
             "language_coach_turn_audio",
             session.id,
             %{
               binary: binary,
               filename: upload.filename,
               content_type: upload.content_type
             },
             current_user
           ),
         turn_number <- session.total_turns + 1,
         {:ok, turn} <-
           %Turn{}
           |> Turn.changeset(%{
             session_id: session.id,
             turn_number: turn_number,
             audio_attachment_id: attachment.id,
             audio_duration_ms: attrs["audio_duration_ms"],
             processing_status: "queued",
             metadata: %{
               "filename" => upload.filename,
               "content_type" => upload.content_type
             }
           })
           |> Repo.insert(prefix: prefix),
         {:ok, _session} <-
           session
           |> Session.changeset(%{total_turns: turn_number})
           |> Repo.update(prefix: prefix),
         {:ok, _job} <-
           %{
             tenant_schema: prefix,
             turn_id: turn.id
           }
           |> ProcessTurnWorker.new(queue: :language_coach)
           |> Oban.insert() do
      {:ok, turn}
    end
  end

  defp validate_audio(binary, content_type) do
    allowed =
      ~w(audio/mpeg audio/mp4 audio/x-m4a audio/wav audio/x-wav audio/webm audio/ogg audio/flac)

    cond do
      byte_size(binary) == 0 -> {:error, :empty_audio}
      byte_size(binary) > 25 * 1024 * 1024 -> {:error, :audio_too_large}
      content_type not in allowed -> {:error, :unsupported_audio_type}
      true -> :ok
    end
  end

  def seed_default_programme do
    prefix = tenant_prefix!()

    attrs = %{
      code: "kids_spoken_english",
      name: "Kids Spoken English",
      description: "Friendly guided English conversation for children.",
      difficulty_level: "beginner",
      system_instruction:
        "You are a safe, patient spoken-English coach for children. Correct only important mistakes. Use short, simple sentences. Praise effort. Do not ask for private information. Keep the conversation educational and age appropriate."
    }

    case Repo.get_by(Programme, [code: attrs.code], prefix: prefix) do
      nil ->
        %Programme{}
        |> Programme.changeset(attrs)
        |> Repo.insert(prefix: prefix)

      programme ->
        {:ok, programme}
    end
  end

  defp tenant_prefix! do
    case Repo.current_tenant() do
      prefix when is_binary(prefix) and prefix != "" ->
        prefix

      _ ->
        raise """
        Language Coach tenant schema is not set.

        Ensure the request uses the :set_tenant pipeline, or call
        OrangeBase.Repo.put_tenant(schema_name) before using Language Coach.
        """
    end
  end
end
