defmodule ComputeiroWeb.EditorialComponents do
  @moduledoc """
  Componentes visuais reutilizáveis da identidade editorial de O Computeiro.

  Mantém os elementos específicos da plataforma separados de
  `ComputeiroWeb.CoreComponents`, priorizando leitura confortável,
  HTML semântico e contraste neutro em modo claro e escuro.
  """

  use Phoenix.Component

  import ComputeiroWeb.CoreComponents, only: [icon: 1]

  @doc """
  Renderiza o cabeçalho introdutório de uma seção ou página.

  ## Exemplos

      <.page_intro
        eyebrow="Fórum cronológico"
        title="Feed"
        subtitle="Discussões técnicas, dúvidas e textos em Markdown, sem algoritmo."
      >
        <:actions>
          <.link navigate={~p"/guia-markdown"}>Guia de Markdown</.link>
        </:actions>
      </.page_intro>
  """
  attr :title, :string, required: true, doc: "título principal (h1) da página ou seção"
  attr :subtitle, :string, default: nil, doc: "descrição breve exibida abaixo do título"
  attr :eyebrow, :string, default: nil, doc: "rótulo curto opcional acima do título"
  attr :class, :any, default: nil, doc: "classes adicionais para o cabeçalho"
  slot :actions, doc: "ações opcionais alinhadas ao lado do cabeçalho"

  def page_intro(assigns) do
    ~H"""
    <header class={[
      "border-b border-base-300 pb-6 mb-8",
      @actions != [] && "flex flex-col gap-4 sm:flex-row sm:items-end sm:justify-between",
      @class
    ]}>
      <div class="space-y-2">
        <p
          :if={@eyebrow}
          class="text-xs font-medium uppercase tracking-wider text-base-content/60"
        >
          {@eyebrow}
        </p>
        <h1 class="text-2xl font-bold tracking-tight text-base-content sm:text-3xl">
          {@title}
        </h1>
        <p :if={@subtitle} class="max-w-prose text-base leading-relaxed text-base-content/75">
          {@subtitle}
        </p>
      </div>
      <div :if={@actions != []} class="flex shrink-0 flex-wrap items-center gap-2">
        {render_slot(@actions)}
      </div>
    </header>
    """
  end

  @doc """
  Renderiza um estado vazio acolhedor para seções ainda sem publicações ou itens.

  ## Exemplos

      <.empty_state
        icon="hero-chat-bubble-left-right"
        title="O feed ainda está em silêncio"
        description="As primeiras discussões chegam assim que o acesso por convites for aberto."
      >
        <:actions>
          <.link navigate={~p"/editorial"}>Ler o editorial</.link>
        </:actions>
      </.empty_state>
  """
  attr :title, :string, required: true, doc: "título do estado vazio"
  attr :description, :string, default: nil, doc: "texto explicativo opcional"
  attr :icon, :string, default: nil, doc: "nome de ícone Heroicons opcional (ex.: hero-inbox)"
  attr :class, :any, default: nil, doc: "classes adicionais para o contêiner"
  slot :inner_block, doc: "conteúdo adicional opcional abaixo da descrição"
  slot :actions, doc: "links ou botões sugeridos para o próximo passo"

  def empty_state(assigns) do
    ~H"""
    <section class={[
      "rounded-lg border border-dashed border-base-300 bg-base-200/45 px-6 py-10 text-center sm:px-10",
      @class
    ]}>
      <div
        :if={@icon}
        class="mx-auto mb-4 flex size-11 items-center justify-center rounded-full border border-base-300 bg-base-100 text-base-content/70"
        aria-hidden="true"
      >
        <.icon name={@icon} class="size-5" />
      </div>

      <h2 class="text-lg font-semibold tracking-tight text-base-content">
        {@title}
      </h2>

      <p
        :if={@description}
        class="mx-auto mt-2 max-w-prose text-sm leading-relaxed text-base-content/75"
      >
        {@description}
      </p>

      <div :if={@inner_block != []} class="mx-auto mt-3 max-w-prose text-sm text-base-content/75">
        {render_slot(@inner_block)}
      </div>

      <div
        :if={@actions != []}
        class="mt-6 flex flex-wrap items-center justify-center gap-3"
      >
        {render_slot(@actions)}
      </div>
    </section>
    """
  end

  @doc """
  Renderiza uma tag ou badge neutra para temas, regiões e metadados.

  ## Exemplos

      <.tag_badge>Elixir</.tag_badge>
      <.tag_badge variant="outline">Nordeste</.tag_badge>
      <.tag_badge variant="active">Todos os temas</.tag_badge>
  """
  attr :variant, :string,
    default: "default",
    values: ~w(default outline active muted),
    doc: "estilo visual neutro da tag"

  attr :class, :any, default: nil, doc: "classes adicionais"
  attr :rest, :global, doc: "atributos HTML adicionais"
  slot :inner_block, required: true

  def tag_badge(assigns) do
    ~H"""
    <span
      class={[
        "inline-flex items-center gap-1 rounded-md px-2.5 py-1 text-xs font-medium leading-none transition-colors",
        tag_variant_class(@variant),
        @class
      ]}
      {@rest}
    >
      {render_slot(@inner_block)}
    </span>
    """
  end

  defp tag_variant_class("default"),
    do: "border border-base-300 bg-base-200 text-base-content/85"

  defp tag_variant_class("outline"),
    do: "border border-base-300 bg-transparent text-base-content/75"

  defp tag_variant_class("active"),
    do: "border border-base-content bg-base-content text-base-100"

  defp tag_variant_class("muted"),
    do: "border border-base-300/70 bg-base-200/50 text-base-content/60"
end
