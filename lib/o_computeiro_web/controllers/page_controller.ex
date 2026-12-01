defmodule ComputeiroWeb.PageController do
  use ComputeiroWeb, :controller

  def home(conn, _params) do
    render(conn, :home, page_title: "Feed", current_path: "/")
  end

  def projects(conn, _params) do
    render(conn, :projects, page_title: "Projetos", current_path: "/projetos")
  end

  def editorial(conn, _params) do
    render(conn, :editorial, page_title: "Editorial", current_path: "/editorial")
  end

  def markdown_guide(conn, _params) do
    render(conn, :markdown_guide,
      page_title: "Guia de Markdown",
      current_path: "/guia-markdown"
    )
  end

  def code_of_conduct(conn, _params) do
    render(conn, :code_of_conduct,
      page_title: "Código de Conduta",
      current_path: "/codigo-de-conduta"
    )
  end

  def feed(conn, _params) do
    base_url = ComputeiroWeb.Endpoint.url()

    xml = """
    <?xml version="1.0" encoding="UTF-8"?>
    <rss version="2.0">
      <channel>
        <title>O Computeiro</title>
        <link>#{base_url}/</link>
        <description>Plataforma comunitária independente para desenvolvedores no Brasil — discussões, projetos e editorial em texto puro.</description>
        <language>pt-BR</language>
      </channel>
    </rss>
    """

    conn
    |> put_resp_content_type("application/rss+xml; charset=utf-8")
    |> send_resp(200, xml)
  end
end
