defmodule ComputeiroWeb.Layouts do
  @moduledoc """
  Layouts e componentes estruturais da aplicação web de O Computeiro.

  Define a casca principal (`app/1`), as notificações flash (`flash_group/1`)
  e o seletor de tema claro/escuro (`theme_toggle/1`).
  """
  use ComputeiroWeb, :html

  # Incorpora todos os templates em layouts/* (como root.html.heex).
  embed_templates "layouts/*"

  @doc """
  Renderiza o layout principal minimalista e semântico de O Computeiro.

  ## Exemplos

      <Layouts.app flash={@flash} current_path="/">
        <h1>Feed</h1>
      </Layouts.app>
  """
  attr :flash, :map, required: true, doc: "mapa de mensagens flash"

  attr :current_scope, :map,
    default: nil,
    doc: "escopo atual da sessão ([Phoenix Scopes](https://phoenix.hexdocs.pm/scopes.html))"

  attr :current_path, :string,
    default: nil,
    doc: "rota atual para destacar o item ativo na navegação com aria-current"

  slot :inner_block, required: true

  def app(assigns) do
    ~H"""
    <a
      href="#conteudo-principal"
      class="sr-only focus:not-sr-only focus:fixed focus:top-3 focus:left-3 focus:z-50 focus:rounded-md focus:border focus:border-base-content focus:bg-base-100 focus:px-4 focus:py-2 focus:text-sm focus:font-medium focus:text-base-content"
    >
      Pular para o conteúdo principal
    </a>

    <header class="border-b border-base-300 bg-base-100">
      <nav
        aria-label="Navegação principal"
        class="mx-auto flex max-w-3xl flex-wrap items-center justify-between gap-x-6 gap-y-3 px-4 py-4 sm:px-6"
      >
        <div class="flex flex-wrap items-center gap-x-6 gap-y-2">
          <.link
            navigate={~p"/"}
            class="text-base font-bold tracking-tight text-base-content transition-opacity hover:opacity-80"
          >
            O Computeiro
          </.link>

          <ul class="flex items-center gap-1 sm:gap-2">
            <li>
              <.link
                navigate={~p"/"}
                aria-current={if @current_path == "/", do: "page"}
                class={nav_link_class(@current_path == "/")}
              >
                Feed
              </.link>
            </li>
            <li>
              <.link
                navigate={~p"/projetos"}
                aria-current={if @current_path == "/projetos", do: "page"}
                class={nav_link_class(@current_path == "/projetos")}
              >
                Projetos
              </.link>
            </li>
            <li>
              <.link
                navigate={~p"/editorial"}
                aria-current={if @current_path == "/editorial", do: "page"}
                class={nav_link_class(@current_path == "/editorial")}
              >
                Editorial
              </.link>
            </li>
          </ul>
        </div>

        <div class="flex items-center gap-3">
          <div class="flex items-center">
            <span
              :if={@current_scope}
              class="rounded-md border border-base-300 bg-base-200 px-2.5 py-1 text-xs font-medium text-base-content"
            >
              Conta conectada
            </span>
            <span
              :if={is_nil(@current_scope)}
              class="rounded-md border border-base-300 px-2.5 py-1 text-xs font-medium text-base-content/65"
              title="Acesso por convites em preparação"
            >
              Entrar · em breve
            </span>
          </div>

          <.theme_toggle />
        </div>
      </nav>
    </header>

    <main
      id="conteudo-principal"
      tabindex="-1"
      class="mx-auto w-full max-w-3xl flex-1 px-4 py-10 sm:px-6"
    >
      {render_slot(@inner_block)}
    </main>

    <footer class="border-t border-base-300 bg-base-100">
      <div class="mx-auto flex max-w-3xl flex-col gap-4 px-4 py-8 text-sm text-base-content/70 sm:flex-row sm:items-center sm:justify-between sm:px-6">
        <p class="text-xs leading-relaxed text-base-content/65">
          <strong class="font-semibold text-base-content/85">O Computeiro</strong>
          — plataforma comunitária independente em texto puro.
        </p>

        <nav aria-label="Links do rodapé">
          <ul class="flex flex-wrap items-center gap-x-5 gap-y-2 text-xs font-medium">
            <li>
              <.link
                navigate={~p"/guia-markdown"}
                aria-current={if @current_path == "/guia-markdown", do: "page"}
                class={footer_link_class(@current_path == "/guia-markdown")}
              >
                Guia de Markdown
              </.link>
            </li>
            <li>
              <.link
                navigate={~p"/codigo-de-conduta"}
                aria-current={if @current_path == "/codigo-de-conduta", do: "page"}
                class={footer_link_class(@current_path == "/codigo-de-conduta")}
              >
                Código de Conduta
              </.link>
            </li>
            <li>
              <a
                href={~p"/feed.xml"}
                class="inline-flex items-center gap-1 text-base-content/75 underline-offset-4 transition-colors hover:text-base-content hover:underline"
              >
                <.icon name="hero-rss-micro" class="size-3.5" />
                <span>RSS</span>
              </a>
            </li>
          </ul>
        </nav>
      </div>
    </footer>

    <.flash_group flash={@flash} />
    """
  end

  defp nav_link_class(true) do
    "rounded-md bg-base-200 px-2.5 py-1.5 text-sm font-semibold text-base-content transition-colors"
  end

  defp nav_link_class(false) do
    "rounded-md px-2.5 py-1.5 text-sm font-medium text-base-content/70 transition-colors hover:bg-base-200/70 hover:text-base-content"
  end

  defp footer_link_class(true) do
    "text-base-content underline underline-offset-4"
  end

  defp footer_link_class(false) do
    "text-base-content/75 underline-offset-4 transition-colors hover:text-base-content hover:underline"
  end

  @doc """
  Exibe o grupo padrão de mensagens flash e alertas de reconexão.

  ## Exemplos

      <.flash_group flash={@flash} />
  """
  attr :flash, :map, required: true, doc: "mapa de mensagens flash"
  attr :id, :string, default: "flash-group", doc: "identificador opcional do contêiner flash"

  def flash_group(assigns) do
    ~H"""
    <div id={@id} aria-live="polite">
      <.flash kind={:info} flash={@flash} />
      <.flash kind={:error} flash={@flash} />

      <.flash
        id="client-error"
        kind={:error}
        title="Sem conexão com a internet"
        phx-disconnected={
          show(".phx-client-error #client-error")
          |> JS.remove_attribute("hidden", to: ".phx-client-error #client-error")
        }
        phx-connected={hide("#client-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        Tentando reconectar
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>

      <.flash
        id="server-error"
        kind={:error}
        title="Algo deu errado na conexão"
        phx-disconnected={
          show(".phx-server-error #server-error")
          |> JS.remove_attribute("hidden", to: ".phx-server-error #server-error")
        }
        phx-connected={hide("#server-error") |> JS.set_attribute({"hidden", ""})}
        hidden
      >
        Tentando reconectar
        <.icon name="hero-arrow-path" class="ml-1 size-3 motion-safe:animate-spin" />
      </.flash>
    </div>
    """
  end

  @doc """
  Seletor de tema (sistema, claro e escuro) integrado aos temas neutros de `app.css`.

  O script inline em `<head>` de `root.html.heex` aplica o tema antes da pintura inicial.
  """
  def theme_toggle(assigns) do
    ~H"""
    <div
      role="group"
      aria-label="Selecionar tema da interface"
      class="relative flex flex-row items-center rounded-full border border-base-300 bg-base-200 p-0.5"
    >
      <div
        aria-hidden="true"
        class="pointer-events-none absolute top-0.5 bottom-0.5 left-0.5 w-[calc((100%-0.25rem)/3)] rounded-full border border-base-300 bg-base-100 [[data-theme=light]_&]:translate-x-full [[data-theme=dark]_&]:translate-x-[200%] [[data-theme-source=system]_&]:!translate-x-0 transition-transform"
      />

      <button
        type="button"
        class="relative z-10 flex cursor-pointer items-center justify-center rounded-full p-1.5 text-base-content/75 transition-colors hover:text-base-content"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="system"
        aria-label="Usar tema do sistema"
        title="Tema do sistema"
      >
        <.icon name="hero-computer-desktop-micro" class="size-3.5" />
      </button>

      <button
        type="button"
        class="relative z-10 flex cursor-pointer items-center justify-center rounded-full p-1.5 text-base-content/75 transition-colors hover:text-base-content"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="light"
        aria-label="Usar tema claro"
        title="Tema claro"
      >
        <.icon name="hero-sun-micro" class="size-3.5" />
      </button>

      <button
        type="button"
        class="relative z-10 flex cursor-pointer items-center justify-center rounded-full p-1.5 text-base-content/75 transition-colors hover:text-base-content"
        phx-click={JS.dispatch("phx:set-theme")}
        data-phx-theme="dark"
        aria-label="Usar tema escuro"
        title="Tema escuro"
      >
        <.icon name="hero-moon-micro" class="size-3.5" />
      </button>
    </div>
    """
  end
end
