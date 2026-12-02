AGENTS.md — Regras para Agentes de IA em O Computeiro

Este repositório é desenvolvido com foco em aprendizado prático de Elixir, Phoenix e OTP. A escrita manual de código de domínio e backend faz parte do objetivo do projeto.

1. Fronteira de Atuação (Regra Geral)

Permitido por padrão: Documentação (README.md, docs/, @moduledoc, @doc, priv/docs/), testes automatizados (test/ com ExUnit e Phoenix.LiveViewTest) e revisão de acessibilidade.

Permitido apenas quando solicitado explicitamente no prompt: Criação ou refatoração de interface gráfica (templates .html.heex, componentes funcionais em lib/o_computeiro_web/components/ e estilos em assets/css/).

Proibido sem autorização expressa: Alterar lógica de negócio em lib/o_computeiro/, criar migrations, schemas Ecto, changesets, queries ou alterar configurações de banco/autenticação.

2. Convenções Técnicas do Projeto

Aplicação OTP: :o_computeiro

Namespaces Elixir: Computeiro (domínio) e ComputeiroWeb (camada web). Nunca usar OComputeiro ou OComputeiroWeb nos nomes de módulos.

Versão e padrões Phoenix: Phoenix 1.8 com:

Rotas verificadas (~p"/...") em vez de helpers antigos.

Layout chamado explicitamente nos templates via <Layouts.app flash={@flash}>.

Suporte ao atributo @current_scope (Phoenix Scopes) preservado em Layouts.app/1.

Estilização com Tailwind CSS, daisyUI e Heroicons (<.icon name="hero-..." />).

Idioma: Toda interface, textos, comentários de UI, rótulos aria-label e documentação devem estar em Português do Brasil (pt-BR).

3. Diretrizes de Interface e Acessibilidade

Identidade visual: Minimalismo editorial — foco em leitura confortável (max-w-prose / max-w-3xl), alto contraste, paleta neutra (modo claro e escuro) e zero elementos de gamificação ou ruído visual.

HTML Semântico obrigatório: Usar <header>, <nav>, <main>, <article>, <section> e <footer> corretamente, além de link de atalho "Pular para o conteúdo principal" (sr-only focus:not-sr-only).

Navegação por teclado: Todos os elementos interativos devem ter foco visível e ordem lógica via Tab.

Leveza: Não instalar pacotes npm nem frameworks JS externos. Preferir HTML semântico, Tailwind/daisyUI e Phoenix.LiveView.JS.

4. Verificação Antes de Concluir

Sempre que alterar arquivos do projeto, validar com:

mix compile --warnings-as-errors (garante rotas ~p válidas e ausência de avisos).

mix format --check-formatted (mantém a formatação padrão do Elixir).

<!-- phoenix-gen-auth-start -->
## Authentication

- **Always** handle authentication flow at the router level with proper redirects
- **Always** be mindful of where to place routes. `phx.gen.auth` creates multiple router plugs and `live_session` scopes:
  - A plug `:fetch_current_scope_for_user` that is included in the default browser pipeline
  - A plug `:require_authenticated_user` that redirects to the log in page when the user is not authenticated
  - A `live_session :current_user` scope - for routes that need the current user but don't require authentication, similar to `:fetch_current_scope_for_user`
  - A `live_session :require_authenticated_user` scope - for routes that require authentication, similar to the plug with the same name
  - In both cases, a `@current_scope` is assigned to the Plug connection and LiveView socket
  - A plug `redirect_if_user_is_authenticated` that redirects to a default path in case the user is authenticated - useful for a registration page that should only be shown to unauthenticated users
- **Always let the user know in which router scopes, `live_session`, and pipeline you are placing the route, AND SAY WHY**
- `phx.gen.auth` assigns the `current_scope` assign - it **does not assign a `current_user` assign**
- Always pass the assign `current_scope` to context modules as first argument. When performing queries, use `current_scope.user` to filter the query results
- To derive/access `current_user` in templates, **always use the `@current_scope.user`**, never use **`@current_user`** in templates or LiveViews
- **Never** duplicate `live_session` names. A `live_session :current_user` can only be defined __once__ in the router, so all routes for the `live_session :current_user`  must be grouped in a single block
- Anytime you hit `current_scope` errors or the logged in session isn't displaying the right content, **always double check the router and ensure you are using the correct plug and `live_session` as described below**

### Routes that require authentication

LiveViews that require login should **always be placed inside the __existing__ `live_session :require_authenticated_user` block**:

    scope "/", AppWeb do
      pipe_through [:browser, :require_authenticated_user]

      live_session :require_authenticated_user,
        on_mount: [{ComputeiroWeb.UserAuth, :require_authenticated}] do
        # phx.gen.auth generated routes
        live "/users/settings", UserLive.Settings, :edit
        live "/users/settings/confirm-email/:token", UserLive.Settings, :confirm_email
        # our own routes that require logged in user
        live "/", MyLiveThatRequiresAuth, :index
      end
    end

Controller routes must be placed in a scope that sets the `:require_authenticated_user` plug:

    scope "/", AppWeb do
      pipe_through [:browser, :require_authenticated_user]

      get "/", MyControllerThatRequiresAuth, :index
    end

### Routes that work with or without authentication

LiveViews that can work with or without authentication, **always use the __existing__ `:current_user` scope**, ie:

    scope "/", MyAppWeb do
      pipe_through [:browser]

      live_session :current_user,
        on_mount: [{ComputeiroWeb.UserAuth, :mount_current_scope}] do
        # our own routes that work with or without authentication
        live "/", PublicLive
      end
    end

Controllers automatically have the `current_scope` available if they use the `:browser` pipeline.

<!-- phoenix-gen-auth-end -->