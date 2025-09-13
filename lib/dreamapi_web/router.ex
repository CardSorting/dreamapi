defmodule DreamapiWeb.Router do
  use DreamapiWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {DreamapiWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
    plug :fetch_session
  end

  scope "/", DreamapiWeb do
    pipe_through :browser

    live "/", HomeLive
    live "/playground", ImageLive
    live "/models", ModelsLive
    live "/models/ranking", ModelsRankingLive
    live "/models/:slug", ModelPlaygroundLive
    live "/models/:slug/download", ModelDownloadLive
  end

  # API routes for model downloads
  scope "/api", DreamapiWeb.Api do
    pipe_through :api

    get "/models/download/:filename", DownloadController, :download_file
    get "/models/:model_slug/:version/download", DownloadController, :download_model_version
    get "/models/:model_slug/downloads/stats", DownloadController, :download_stats
    get "/models/files/:filename/info", DownloadController, :file_info
  end

  # Enable LiveDashboard in development
  if Application.compile_env(:dreamapi, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: DreamapiWeb.Telemetry
    end
  end
end
