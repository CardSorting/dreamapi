defmodule DreamapiWeb.PageController do
  use DreamapiWeb, :controller

  def home(conn, _params) do
    render(conn, :home)
  end
end
