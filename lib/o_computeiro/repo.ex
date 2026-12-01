defmodule Computeiro.Repo do
  use Ecto.Repo,
    otp_app: :o_computeiro,
    adapter: Ecto.Adapters.Postgres
end
