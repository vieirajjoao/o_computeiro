defmodule ComputeiroWeb.PageController do
  use ComputeiroWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
