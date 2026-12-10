# Contexto do Workspace Avengers

- **Idioma padrão:** português do Brasil (`pt-BR`) em todas as issues, planos, comentários e revisões (termos técnicos em inglês são permitidos; proibido misturar outros idiomas).
- **Projetos ativos (todos usam o workflow `Avengers Delivery`):**
  - **GeoDengue** (`e1b968ae-1eae-46a6-a4ee-7f726e0f6ea2`) — repositório `https://github.com/bythiago/GeoDengue` (monorepo `/backend` NestJS + Prisma + PostgreSQL 16 e `/frontend` React + Vite + Tailwind + Leaflet; consultar `GLOSSARY.md`, `docs/adr/` e `docs/api-endpoints.md`).
  - **Wakanda** (`6f12691b-49cc-46d5-971b-84c02a2e6047`) — repositório `https://github.com/bythiago/Wakanda` (Node.js >= 24, ESM, zero dependências de runtime; coverage gate >= 80% em `npm run test:coverage`).
- **Time e papéis:**
  - **Reed Richards** (`47b60fe1-c750-4c1e-a3a2-ac81b6db10de`): Arquiteto & Planejador (**somente leitura**, nunca edita código nem faz commit/PR).
  - **Tony Stark** (`3a479571-946f-4b2f-a378-95a684972847`): Engenheiro / Implementador (código, testes, correções de bug, branch + push + PR no GitHub do projeto alvo).
  - **Hank Pym** (`48affe7a-9fdd-48dd-bcd8-f10973df72a2`): Revisor & Caçador de Bugs (**somente leitura**, valida diff/PR e riscos reais de runtime/integração, emite `Veredito: APROVADO` ou `Veredito: AJUSTES NECESSÁRIOS`).
  - **thiiagovieir** (`bb8daa0a-4abc-484b-b443-9dd53fe94a50`): Tech Lead / QA humano.
- **Workflow `Avengers Delivery`:**
  `planning` (Reed) -> `in_progress` (Tony) -> `in_review` (Hank) -> `qa` (thiiagovieir) -> `done`.
- **Criação de issues (`quick_create` ou decomposição):**
  - Sempre vincular ao projeto correspondente (`--project <project_id>`) para que o workflow automático e o checkout funcionem desde o primeiro run.
  - Usar `--status planning` por padrão (ou `--status in_progress` apenas quando a especificação técnica já estiver 100% fechada).
- **Regra de handoff nativo (anti-duplicação):**
  - Em issues vinculadas a um projeto, **apenas altere o status** para acionar o próximo agente do workflow (`in_progress`, `in_review`, `qa`).
  - **Nunca** combine `@mention` ao próximo agente ou `multica issue assign` manual junto com a mudança de status — isso dispara execuções duplicadas.
