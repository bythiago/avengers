# Avengers — Backup de Agentes e Skills (Multica)

Backup estruturado dos agentes, skills, workflow automático, status customizados e contexto compartilhado do workspace **Avengers** no Multica.

## Estrutura do Repositório

```text
.
├── agents/                  # Definições e instruções individuais de cada agente
│   ├── reed-richards/       # Arquiteto & Planejador (somente leitura)
│   ├── tony-stark/          # Engenheiro / Implementador
│   └── hank-pym/            # Revisor & Caçador de Bugs (somente leitura)
├── skills/                  # Skills vinculadas aos agentes (SKILL.md + arquivos auxiliares)
│   ├── avengers-protocol/
│   ├── code-review/
│   ├── diagnosing-bugs/
│   ├── domain-modeling/     # Inclui ADR-FORMAT.md e GLOSSARY-FORMAT.md
│   ├── jarvis/              # Skill local (CLI) para criação e disparo de issues no Multica
│   ├── security-audit/      # Inclui guias ATTACK-CLASSES, CLIENT-SIDE, DATA-ISOLATION, SUPPLY-CHAIN, WEB-PROTOCOL
│   └── tdd/
├── workflows/
│   ├── avengers-delivery.json  # Workflow automático com instruções por etapa e handoffs
│   └── issue-statuses.json     # Catálogo de status (incluindo os customizados planning e qa)
└── workspace/
    ├── CONTEXT.md           # Contexto global do workspace injetado nos runs dos agentes
    └── workspace.json       # Metadados do workspace
```

## Time de Agentes

| Agente | Papel | Modelo | Runtime | Skills |
| --- | --- | --- | --- | --- |
| 🦸‍♂️ **Reed Richards** | Arquiteto & Planejador (`planning`, somente leitura) | `gemini-3.8-flash-medium` | `antigravity` (`local`) | `avengers-protocol`, `domain-modeling` |
| 🤓 **Tony Stark** | Engenheiro / Implementador (`in_progress`) | `gemini-3.8-flash-medium` | `antigravity` (`local`) | `avengers-protocol`, `tdd`, `diagnosing-bugs` |
| 🐜 **Hank Pym** | Revisor & Caçador de Bugs (`in_review`, somente leitura) | `gemini-3.8-flash-high` | `antigravity` (`local`) | `avengers-protocol`, `code-review`, `security-audit` |

> **Nota:** Nenhum agente possui `custom_env` ou servidores MCP configurados; nenhuma credencial ou segredo está incluído neste backup.

## Workflow `Avengers Delivery`

```mermaid
flowchart LR
    backlog["Backlog"] --> todo["Todo"]
    todo --> planning["Planning (Reed Richards)"]
    planning --> in_progress["In Progress (Tony Stark)"]
    in_progress --> in_review["In Review (Hank Pym)"]
    in_review -->|Aprovado| qa["QA (Humano)"]
    in_review -->|Bloqueante| in_progress
    qa -->|Aprovado| done["Done"]
    qa -->|Ajustes| in_progress
```

### Status Customizados

- `planning` (**Planning**, categoria `in_progress`, cor `#8b5cf6`, ícone `circle`)
- `qa` (**QA**, categoria `in_progress`, cor `#06b6d4`, ícone `three_quarters`)

## Skills

| Skill | Revisão | Arquivos Extras | Agentes Vinculados |
| --- | --- | --- | --- |
| [`avengers-protocol`](./skills/avengers-protocol/SKILL.md) | 4 | — | Reed Richards, Tony Stark, Hank Pym |
| [`domain-modeling`](./skills/domain-modeling/SKILL.md) | 3 | `ADR-FORMAT.md`, `GLOSSARY-FORMAT.md` | Reed Richards |
| [`tdd`](./skills/tdd/SKILL.md) | 1 | — | Tony Stark |
| [`diagnosing-bugs`](./skills/diagnosing-bugs/SKILL.md) | 1 | — | Tony Stark |
| [`code-review`](./skills/code-review/SKILL.md) | 1 | — | Hank Pym |
| [`security-audit`](./skills/security-audit/SKILL.md) | 6 | `ATTACK-CLASSES.md`, `CLIENT-SIDE.md`, `DATA-ISOLATION-AND-LIFECYCLE.md`, `SUPPLY-CHAIN-AND-RELEASE.md`, `WEB-PROTOCOL-AND-AUTH.md` | Hank Pym |
| [`jarvis`](./skills/jarvis/SKILL.md) | local | `references/issue-template.md`, `scripts/discover.sh` | Local (`~/.gemini/config/skills/jarvis`) |
