# Contexto do Projeto — O Computeiro

## 1. Propósito
**O Computeiro** é uma plataforma comunitária independente para desenvolvedores no Brasil, voltada à **emancipação computacional**, ao **desenvolvimento tecnológico nacional e popular** e à **formação técnica voltada à vida real**.

### Pilares do MVP
1. **Feed (Fórum):** Discussões assíncronas, dúvidas técnicas, artigos e links comentados em Markdown, ordenados cronologicamente (sem algoritmo de engajamento nem karma).
2. **Projetos (Vitrine Viva):** Fichas de iniciativas reais em andamento, abertas à colaboração comunitária (não é portfólio corporativo).
3. **Editorial:** Artigos de posicionamento e notas da plataforma no mesmo formato aberto de leitura.
4. **Guia de Markdown:** Documentação viva e pedagógica sobre texto puro e acessibilidade.
5. **Acesso por Convites:** Entrada gradual para preservar a qualidade das trocas.

## 2. Estado Atual da Base (`lib/`)
- `lib/o_computeiro/application.ex` — Árvore de supervisão OTP (`Telemetry`, `Repo`, `DNSCluster`, `PubSub`, `Endpoint`).
- `lib/o_computeiro/repo.ex` — Ecto Repo conectado ao PostgreSQL.
- `lib/o_computeiro_web.ex` — Macros de importação (`:router`, `:controller`, `:html`, `:live_view`, `:live_component`).
- `lib/o_computeiro_web/endpoint.ex` — Plugs HTTP e socket `/live`.
- `lib/o_computeiro_web/router.ex` — Pipeline `:browser` e rota inicial `GET /`.
- `lib/o_computeiro_web/components/core_components.ex` — Componentes base (`flash`, `button`, `input`, `header`, `table`, `list`, `icon`).
- `lib/o_computeiro_web/components/layouts.ex` — `Layouts.app/1` (limpo, pronto para receber a estrutura da Issue #3), `flash_group/1` e `theme_toggle/1`.
- `lib/o_computeiro_web/components/layouts/root.html.heex` — Casca HTML5 base.
- `lib/o_computeiro_web/controllers/page_controller.ex` e `page_html/home.html.heex` — Controller e página inicial limpos.

## 3. Mapa de Rotas Planejadas para a Issue #3 (Interface Base)
- `GET /` — Feed (esqueleto visual)
- `GET /projetos` — Projetos (esqueleto visual)
- `GET /editorial` — Editorial de lançamento
- `GET /guia-markdown` — Guia de Markdown (estrutura inicial)
- `GET /codigo-de-conduta` — Código de Conduta
- `GET /feed.xml` — Endpoint RSS (placeholder XML válido ou link preparado)