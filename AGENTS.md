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