defmodule ComputeiroWeb.Router do
  use ComputeiroWeb, :router

  pipeline :browser do
    plug :accepts, ["html"]
    plug :fetch_session
    plug :fetch_live_flash
    plug :put_root_layout, html: {ComputeiroWeb.Layouts, :root}
    plug :protect_from_forgery
    plug :put_secure_browser_headers
  end

  pipeline :api do
    plug :accepts, ["json"]
  end

  pipeline :feed do
    plug :put_secure_browser_headers
  end

  scope "/", ComputeiroWeb do
    pipe_through :browser

    get "/", PageController, :home
    get "/projetos", PageController, :projects
    get "/editorial", PageController, :editorial
    get "/guia-markdown", PageController, :markdown_guide
    get "/codigo-de-conduta", PageController, :code_of_conduct
  end

  scope "/", ComputeiroWeb do
    pipe_through :feed

    get "/feed.xml", PageController, :feed
  end

  # Other scopes may use custom stacks.
  # scope "/api", ComputeiroWeb do
  #   pipe_through :api
  # end

  # Enable LiveDashboard and Swoosh mailbox preview in development
  if Application.compile_env(:o_computeiro, :dev_routes) do
    # If you want to use the LiveDashboard in production, you should put
    # it behind authentication and allow only admins to access it.
    # If your application does not have an admins-only section yet,
    # you can use Plug.BasicAuth to set up some basic authentication
    # as long as you are also using SSL (which you should anyway).
    import Phoenix.LiveDashboard.Router

    scope "/dev" do
      pipe_through :browser

      live_dashboard "/dashboard", metrics: ComputeiroWeb.Telemetry
      forward "/mailbox", Plug.Swoosh.MailboxPreview
    end
  end
end
