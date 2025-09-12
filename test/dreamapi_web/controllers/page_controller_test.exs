defmodule DreamapiWeb.PageControllerTest do
  use DreamapiWeb.ConnCase

  test "GET /", %{conn: conn} do
    conn = get(conn, ~p"/")
    assert html_response(conn, 200) =~ "The unified API that brings together the world's best AI image generation models"
  end
end
