defmodule ComputeiroWeb.PageControllerTest do
  use ComputeiroWeb.ConnCase, async: true

  test "GET / renderiza o Feed com layout semântico e acessibilidade", %{conn: conn} do
    conn = get(conn, ~p"/")
    html = html_response(conn, 200)

    assert html =~ ~s(lang="pt-BR")
    assert html =~ "Feed · O Computeiro"
    assert html =~ "Pular para o conteúdo principal"
    assert html =~ ~s(id="conteudo-principal")
    assert html =~ ~s(aria-label="Navegação principal")
    assert html =~ ~s(aria-current="page")
    assert html =~ "Filtros por tema e região"
    assert html =~ "O feed está pronto para as primeiras conversas"
  end

  test "GET /projetos renderiza a vitrine de projetos", %{conn: conn} do
    conn = get(conn, ~p"/projetos")
    html = html_response(conn, 200)

    assert html =~ "Projetos · O Computeiro"
    assert html =~ "Nenhuma iniciativa publicada ainda"
    assert html =~ "Como serão apresentadas as fichas de projeto"
  end

  test "GET /editorial renderiza a prévia do editorial de lançamento", %{conn: conn} do
    conn = get(conn, ~p"/editorial")
    html = html_response(conn, 200)

    assert html =~ "Editorial · O Computeiro"
    assert html =~ "Computação para melhorar a vida real: além da fábrica de sistemas privados"
    assert html =~ ~r/<article[^>]*class="[^"]*\bprose\b/
  end

  test "GET /guia-markdown renderiza o Guia de Markdown", %{conn: conn} do
    conn = get(conn, ~p"/guia-markdown")
    html = html_response(conn, 200)

    assert html =~ "Guia de Markdown · O Computeiro"
    assert html =~ "Por que texto puro?"
    assert html =~ "Exemplos básicos: sintaxe e resultado"
  end

  test "GET /codigo-de-conduta renderiza o Código de Conduta", %{conn: conn} do
    conn = get(conn, ~p"/codigo-de-conduta")
    html = html_response(conn, 200)

    assert html =~ "Código de Conduta · O Computeiro"
    assert html =~ "1. O que cultivamos"
    assert html =~ "2. O que não é tolerado"
  end

  test "GET /feed.xml retorna XML RSS 2.0 válido", %{conn: conn} do
    conn = get(conn, ~p"/feed.xml")
    body = response(conn, 200)

    assert get_resp_header(conn, "content-type") |> List.first() =~ "application/rss+xml"
    assert body =~ ~s(<rss version="2.0">)
    assert body =~ "<title>O Computeiro</title>"
    assert body =~ "<language>pt-BR</language>"
  end
end
