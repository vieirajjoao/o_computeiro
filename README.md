# O Computeiro

Plataforma comunitária open source em português voltada à emancipação computacional, escrita em texto puro (Markdown), discussões técnicas assíncronas e colaboração em projetos reais — construída em **Elixir**, **Phoenix LiveView**, **Ecto** e **PostgreSQL**.

---

## Contexto

**O Computeiro** nasce como alternativa calma a redes orientadas por algoritmo e métricas de retenção. A proposta é simples:

- **Feed cronológico** para discussões técnicas, relatos e dúvidas em Markdown sem ranqueamento artificial.
- **Vitrine viva de projetos** comunitários e open source vinculados às discussões do Feed.
- **Editorial e Guia de Markdown** incentivando acessibilidade, HTML semântico e texto puro durável.
- **Crescimento gradual por convites**, preservando a qualidade das trocas desde o início.

---

## Arquitetura e Decisões Técnicas (BEAM / Elixir)

A aplicação (OTP app `:o_computeiro`) segue a separação estrita entre domínio (`Computeiro`) e interface web (`ComputeiroWeb`), priorizando clareza arquitetural, integridade no banco de dados e mínimo JavaScript no cliente.

- **Runtime OTP & Observabilidade:** Árvore de supervisão (`Computeiro.Application`) com estratégia `:one_for_one` gerenciando `ComputeiroWeb.Telemetry`, `Computeiro.Repo`, `Phoenix.PubSub` e `ComputeiroWeb.Endpoint`, com métricas da BEAM/Ecto/Phoenix expostas em `/dev/dashboard` (dev).
- **Phoenix 1.8 & LiveView:** Autenticação baseada em **Scopes** (`@current_scope`), rotas verificadas em tempo de compilação (`~p`), componentes funcionais HEEx (`CoreComponents` + `EditorialComponents`), HTML semântico (`nav`, `main`, `footer`, *skip link*, `aria-current`) e página `404` personalizada em `pt-BR`.
- **Ecto & PostgreSQL:** Coluna `username` em `:citext` com índice único *case-insensitive*, `Ecto.Enum` para papéis (`:member`, `:moderator`, `:admin`), políticas explícitas de integridade referencial (`on_delete: :nilify_all` e `:delete_all`) e changesets segregados por caso de uso (`registration_changeset/3`, `email_changeset/3`, `profile_changeset/3`) com `unique_constraint/2` sempre ativo independentemente de `validate_unique`.
- **Interoperabilidade Erlang:** Geração de códigos de convite criptograficamente seguros e URL-safe via `:crypto.strong_rand_bytes/1` + `Base.url_encode64/2`.
- **Testes Orientados a Falhas:** **150 testes ExUnit** cobrindo fluxos de autenticação, rotas, valores de borda, proteção contra *mass assignment*, fronteiras determinísticas de expiração e constraints reais no PostgreSQL.

---

## Roadmap (MVP)

O desenvolvimento é organizado em marcos pequenos gerenciados nas [Issues](https://github.com/vieirajjoao/o_computeiro/issues) e [Milestones](https://github.com/vieirajjoao/o_computeiro/milestones) do repositório:

| Marco | Escopo | Status |
| :--- | :--- | :--- |
| **M0 — Fundação e Ambiente** | Setup Elixir/Phoenix, Postgres persistente, governança (`AGENTS.md`), layout semântico e páginas estruturais | Concluído |
| **M1 — Contas e Convites** | Autenticação/perfil (`User`), schema `Invite`, cadastro atômico com `Ecto.Multi` + `FOR UPDATE` e tela de convites | Em andamento (`#4` e `#5` concluídas; `#6` próxima) |
| **M2 — Motor Markdown e Guia** | Renderização segura (`MDEx`, `unsafe_: false`), linter educativo de acessibilidade e rotas `.md` | Planejado |
| **M3 — Feed e Comentários** | Posts, tags, editor LiveView com preview/templates/JS Hook mínimo e comentários aninhados | Planejado |
| **M4 — Projetos e Moderação** | Vitrine de projetos comunitários, moderação básica, feed RSS (`/feed.xml`) e guia de deploy (`mix release` + Caddy) | Planejado |

---

## Como Executar Localmente

### Pré-requisitos

- Erlang/OTP e Elixir (recomendado via [`mise`](https://mise.jdx.dev/))
- PostgreSQL 16+ (ou Docker)

### Passo a passo

1. **Suba o PostgreSQL (exemplo via Docker):**

   ```bash
   docker run -d --name computeiro-pg \
     -e POSTGRES_USER=postgres \
     -e POSTGRES_PASSWORD=postgres \
     -p 5432:5432 \
     postgres:16-alpine
   ```

2. **Instale dependências, crie o banco e rode as migrations:**

   ```bash
   mix setup
   ```

3. **Execute a suíte de testes e verificações:**

   ```bash
   mix compile --warnings-as-errors
   mix format --check-formatted
   mix test
   ```

4. **Inicie o servidor em desenvolvimento:**

   ```bash
   iex -S mix phx.server
   ```

   Acesse `http://localhost:4000` (prévia local de e-mails em `/dev/mailbox` e métricas da BEAM em `/dev/dashboard`).

---

## Contribuição e Governança

Contribuições, sugestões de arquitetura e revisões são bem-vindas via **Issues** e **Pull Requests** direcionados à branch `develop`.

- **Código manual vs. IA (`AGENTS.md`):** Este projeto também tem propósito de domínio profundo do ecossistema Elixir/BEAM. O código de domínio e backend (`lib/`, `priv/repo/migrations/`) é escrito manualmente por humanos; agentes de IA têm atuação restrita a testes automatizados (`test/`) e documentação (`docs/`, `@doc`).
- **Fluxo de trabalho:** Crie uma branch curta a partir da `develop` (ex.: `feat/06-register-with-invite`), mantenha `mix compile --warnings-as-errors`, `mix format --check-formatted` e `mix test` verdes antes de abrir o PR.

---

## Licença

Copyright (c) 2026 João Vitor Serra Vieira.

Este projeto é distribuído sob a licença **[Apache-2.0]** — consulte o arquivo [`LICENSE`](LICENSE) para mais detalhes.