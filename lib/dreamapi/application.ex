defmodule Dreamapi.Application do
  # See https://hexdocs.pm/elixir/Application.html
  # for more information on OTP Applications
  @moduledoc false

  use Application

  @impl true
  def start(_type, _args) do
    children = [
      DreamapiWeb.Telemetry,
      {DNSCluster, query: Application.get_env(:dreamapi, :dns_cluster_query) || :ignore},
      {Phoenix.PubSub, name: Dreamapi.PubSub},
      # Start the Ecto repository
      Dreamapi.Repo,
      # Start a worker by calling: Dreamapi.Worker.start_link(arg)
      # {Dreamapi.Worker, arg},
      # Start to serve requests, typically the last entry
      DreamapiWeb.Endpoint
    ]

    # See https://hexdocs.pm/elixir/Supervisor.html
    # for other strategies and supported options
    opts = [strategy: :one_for_one, name: Dreamapi.Supervisor]
    Supervisor.start_link(children, opts)
  end

  # Tell Phoenix to update the endpoint configuration
  # whenever the application is updated.
  @impl true
  def config_change(changed, _new, removed) do
    DreamapiWeb.Endpoint.config_change(changed, removed)
    :ok
  end
end
