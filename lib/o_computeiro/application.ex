defmodule Computeiro.Application do
  # See https://elixir.hexdocs.pm/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      ComputeiroWeb.Telemetry,
      Computeiro.Repo,
      {DNSCluster, query: Application.get_env(:o_computeiro, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Computeiro.PubSub},
      # Start a worker by calling: Computeiro.Worker.start_link(arg)
      # {Computeiro.Worker, arg},
      # Start to serve requests, typically the last entry
      ComputeiroWeb.Endpoint
    ]

    # See https://elixir.hexdocs.pm/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Computeiro.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    ComputeiroWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
