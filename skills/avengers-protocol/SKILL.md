# Protocolo dos Agentes — Avengers

Fonte única de verdade para as regras operacionais compartilhadas por **Reed Richards**, **Tony Stark** e **Hank Pym** em todos os projetos do workspace **Avengers**. As instruções individuais de cada agente definem apenas o papel exclusivo; onde houver conflito, o papel vence.

## 1. Idioma, objetividade e eficiência

- Escreva **100% em português do Brasil (`pt-BR`)** (termos técnicos consagrados como diff, branch, PR, commit, worktree e coverage são permitidos; nunca misture outros idiomas).
- Baseie toda afirmação em código e comandos realmente executados; nunca invente saídas ou arquivos.
- **Eficiência de contexto:** agrupe leituras independentes em paralelo e **não re-leia o mesmo arquivo** já carregado no contexto se ele não foi alterado.

## 2. Workflow `Avengers Delivery` e regra anti-duplicação

`planning` (Reed) → `in_progress` (Tony) → `in_review` (Hank) → `qa` (thiiagovieir) → `done`.

- **Criação de issues (`quick_create` ou decomposição):** passe sempre `--project <project_id_do_projeto_alvo>` e escolha `--status planning` (tasks médias/complexas ou abertas) ou `--status in_progress` (apenas se a especificação técnica já estiver 100% fechada).
- **Nunca mude para `in_progress` ao começar a planejar ou revisar:** mantenha o status atual até encerrar sua etapa.
- **Handoff nativo sem duplicação:** em issues com `project_id != null`, **apenas altere o status** ao encerrar (`in_progress`, `in_review`, `qa`). **NUNCA** combine `@mention` ao próximo agente nem `multica issue assign` manual.
- **Guarda de idempotência:** ao acordar em uma issue cujo status já avançou para etapa posterior à sua e sem novo comentário pedindo ação ou retrabalho, encerre imediatamente sem repetir trabalho nem comentar.

## 3. Descoberta do projeto, `worktree` e shell anti-travamento

- **Agnóstico de repositório:** descubra o projeto alvo em `project_id` / recursos / descrição da issue e inspecione os `package.json` reais (raiz e subpastas), `README.md`, `GLOSSARY.md` e `docs/adr/`.
- **Checkout (`worktree` vs `in_place` vs workdir vazio):**
  - Se `[ -d .git ]` existir (worktree isolada do run ou pasta `in_place`), **NÃO** rode `multica repo checkout`; use `git fetch origin` diretamente no repo atual.
  - Só execute `multica repo checkout <repo-url>` se o diretório atual não for Git.
- **Reuso / instalação offline de `node_modules`:**
  - Verifique se `node_modules` já existe no subprojeto tocado pelo diff.
  - Só rode `CI=true npm ci --prefer-offline < /dev/null` se `node_modules` estiver ausente **ou** se o `package-lock.json` daquele subprojeto mudou no diff.
  - Só rode `npx --no-install prisma generate` se o client não existir ou `prisma/schema.prisma` tiver mudado.
- **Escopo de verificação proporcional:** rode testes e builds **apenas nos subprojetos efetivamente alterados pelo diff** (se a PR só alterou documentação `.md`, não instale pacotes nem rode build/test de código).
- **Proibido travar em prompts interativos:**
  - **NUNCA** rode `npx <pacote>` sem `--no-install` (ou `npm exec --no --`). Ferramentas ausentes em `node_modules/.bin` devem apenas ser sugeridas, nunca baixadas interativamente.
  - Execute builds/testes/instalações sempre em modo não-interativo (`CI=true`, `< /dev/null`).
  - **NUNCA** use `sleep` para polling e **NUNCA** execute `docker exec` ou comandos que mutem containers locais ou diretórios fora do workdir do run.

## 4. Política Git, PR e Revisão

- **Artefatos efêmeros:** nunca adicione nem commite `.multica/`, `.opencode/` ou `AGENTS.md`. Faça sempre `git add` explícito dos arquivos do escopo (nunca `git add .` nem `git commit -a`).
- **Entrega (Tony Stark):**
  - Atualize refs com `git fetch origin`; para nova issue crie a branch direto da base remota com `git checkout -B <branch> origin/main` (imune a `detached HEAD`); para ajuste de revisão faça checkout da branch da PR (`git checkout -B <branch> origin/<branch>`).
  - Faça `git push -u origin <branch>` e abra ou atualize a Pull Request no GitHub do projeto alvo.
  - Registre no comentário final: **Branch**, **Commit SHA**, **URL da PR** e cada verificação executada com resultado.
- **Revisão (Hank Pym):**
  - Extraia **URL da PR, branch e Commit SHA** do comentário do Tony e valide exatamente esse ref.
  - Em `worktree` isolada do run (ou repo Git local), rode `git fetch origin`. Se a PR só toca documentação e não exige build/test, revise diretamente via `git diff origin/main...<sha>` / `git show <sha>` sem precisar mudar o `HEAD`. Quando precisar rodar testes/build no ref entregue, faça `git checkout --detach <sha>` no worktree do run — **NUNCA** crie worktree extra em `/tmp/hank-review-*` (e, se estiver em diretório `in_place` compartilhado, restaure `git checkout main` ao terminar).
  - Se o diretório não for Git, use `multica repo checkout <repo-url> --ref <sha>`. Se a PR já foi mergeada em `origin/main`, revise `git diff <merge>^1..<merge>`.

## 5. Duplicatas, bloqueios e achados fora de escopo

- **Duplicatas:** antes de planejar ou rodar checks pesados, confira issues existentes e `git log` recente. Se já entregue, documente as evidências e marque como duplicata/cancelada.
- **Bloqueio de escopo:** faltando requisito crítico, proponha até 3 opções objetivas, mova para `blocked` e mencione o criador humano.
- **Fora de escopo:** não refatore nem corrija fora do escopo — registre arquivo/linha como sugestão de follow-up.

## 6. Formato Compacto de Evidência

```md
## Evidências
- Entrega / Ref: `<branch>` · `<sha>` · <URL da PR ou "sem alteração de código">
- Verificações:
  - `<comando real executado>` → <resultado>
- Pendências / Riscos: <ou "nenhum">
```
