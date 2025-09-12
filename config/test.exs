import Config

# Configure the database for test environment
config :dreamapi, Dreamapi.Repo,
  database: Path.expand("../dreamapi_test.db", Path.dirname(__ENV__.file)),
  pool_size: 5,
  pool: Ecto.Adapters.SQL.Sandbox

# We don't run a server during test. If one is required,
# you can enable the server option below.
config :dreamapi, DreamapiWeb.Endpoint,
  http: [ip: {127, 0, 0, 1}, port: 4002],
  secret_key_base: "qlAQDWKtdjk7aQvUNy1nCmoWagUjCvIiwIx6XTuSWGR36qJQ5mC6Th8UphYJsd/K",
  server: false

# Print only warnings and errors during test
config :logger, level: :warning

# Initialize plugs at runtime for faster test compilation
config :phoenix, :plug_init_mode, :runtime

# Enable helpful, but potentially expensive runtime checks
config :phoenix_live_view,
  enable_expensive_runtime_checks: true
