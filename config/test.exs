import Config

# Only in tests, remove the complexity from the password hashing algorithm
config :bcrypt_elixir, :log_rounds, 1

# Configure your database
#
# The MIX_TEST_PARTITION environment variable can be used
# to provide built-in test partitioning in CI environment.
# Run `mix help test` for more information.
config :orange_base, OrangeBase.Repo,
  username: "postgres",
  password: "postgres",
  hostname: "localhost",
  database: "orange_base_test#{System.get_env("MIX_TEST_PARTITION")}",
  pool: Ecto.Adapters.SQL.Sandbox,
  pool_size: System.schedulers_online() * 2

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :orange_base, OrangeBaseWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "XefEu4aLqrilslzU+RL/HQlkGI4U89d2ggdwWe6ROY+j8vXDrjb5vag1Jd7vLbMl",
  server: false

# In test we don't send emails
config :orange_base, OrangeBase.Mailer, adapter: Swoosh.Adapters.Test

# Disable swoosh api client as it is only required for production adapters
config :swoosh, :api_client, false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Enable helpful, but potentially expensive runtime checks
config :phoenix_live_view,
  enable_expensive_runtime_checks: true

# Sort query params output of verified routes for robust url comparisons
config :phoenix,
  sort_verified_routes_query_params: true

config :orange_base, Oban,
  repo: OrangeBase.Repo,
  queues: [
    default: 10,
    notifications: 20,
    maintenance: 5
  ],
  plugins: [
    {Oban.Plugins.Pruner, max_age: 60 * 60 * 24 * 7},
    {Oban.Plugins.Cron,
     crontab: [
       {"0 3 * * *", OrangeBase.Workers.PurgeWorker}
     ]}
  ]

# ── config/test.exs ─────────────────────────────────────────────────
# Run jobs inline & synchronously in tests (no separate queue process).

config :orange_base, Oban, testing: :inline

# ── Local attachment storage root (config/config.exs or per-env) ────
config :orange_base, OrangeBase.Attachments.Storage,
  root: Path.expand("priv/uploads")
