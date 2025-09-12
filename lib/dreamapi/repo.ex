defmodule Dreamapi.Repo do
  use Ecto.Repo,
    otp_app: :dreamapi,
    adapter: Ecto.Adapters.SQLite3
end
