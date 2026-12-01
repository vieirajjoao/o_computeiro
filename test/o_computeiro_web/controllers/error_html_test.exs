defmodule ComputeiroWeb.ErrorHTMLTest do
  use ComputeiroWeb.ConnCase, async: true

  # Bring render_to_string/4 for testing custom views
  import Phoenix.Template, only: [render_to_string: 4]

  test "renderiza página 404.html amigável em português no layout da plataforma" do
    html = render_to_string(ComputeiroWeb.ErrorHTML, "404", "html", [])

    assert html =~ ~s(lang="pt-BR")
    assert html =~ "Página não encontrada"
    assert html =~ "Erro 404"
    assert html =~ "Voltar para o Feed"
    assert html =~ "Pular para o conteúdo principal"
  end

  test "renderiza 500.html com fallback padrão" do
    assert render_to_string(ComputeiroWeb.ErrorHTML, "500", "html", []) == "Internal Server Error"
  end
end
