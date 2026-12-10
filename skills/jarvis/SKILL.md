---
name: jarvis
description: Use quando o usuário chamar "Jarvis," (ou "@jarvis") ou pedir para criar, estruturar ou iniciar issues diretamente no Multica. Descobre workspace, Project, modo git worktree/in_place, workflow automático e issues abertas em uma chamada, escreve issues em pt-BR fundamentadas no código e dispara sempre via workflow automático nativo.
---

# Jarvis — criação de issues no Multica

Trate o texto após `Jarvis,` / `@jarvis` como a tarefa. Escreva respostas e issues em **português do Brasil** (termos técnicos consagrados são permitidos). **Nunca** altere código, faça commit/push/deploy ou rode `multica workspace switch`.

## 1. Descoberta em 1 chamada

Execute o helper da skill passando `--workspace` / `--project` apenas se o usuário citou explicitamente:

```bash
~/.gemini/config/skills/jarvis/scripts/discover.sh [--workspace <id|slug|nome>] [--project <id|título>]
```

- Se `status` for `ambiguous_workspace` ou `ambiguous_project`, faça **uma pergunta curta** com as opções retornadas antes de criar qualquer issue.
- Confira `workflow.auto_steps`. Se o projeto **não tiver** workflow com handler automático, **avise o usuário antes de criar/disparar** (não improvise atribuição manual).
- Use `open_issues` para evitar duplicatas e detectar colisões com issues em andamento.

## 2. Calibrar inspeção e escolher status inicial

| Tipo de tarefa | Inspeção do código | Modelo ([issue-template.md](references/issue-template.md)) | `--status` inicial |
| --- | --- | --- | --- |
| **Simples / escopo fechado** (docs, ajuste pontual de UI em 1–2 arquivos, fix localizado sem schema/contrato/auth) | Inspeciona arquivos reais e fecha critérios + checks exatos | **Modelo A (Spec Fechada)** | `in_progress` (ou status do executor) |
| **Bug / regressão / performance** de causa desconhecida | Confirma sintoma e comando que falha (sem entregar diagnóstico pronto) | **Modelo A (Spec Fechada)** | Status do agente com `diagnosing-bugs` |
| **Média / complexa ou aberta** (feature multi-camada, schema/migration, contrato REST, auth/segurança, refatoração) | Checagem leve (duplicatas, caminhos principais e `GLOSSARY.md`/ADRs) | **Modelo B (Enxuta)** | `planning` (quando houver planejador) |
| **Pedido explícito "só criar / sem iniciar"** | Conforme complexidade | Modelo A ou B | `todo` (ou `backlog`) |

- Sempre revise `Critérios × Fora de escopo × Predecessoras` (ver [references/issue-template.md](references/issue-template.md)) antes de criar.

## 3. Criar issue(s) com `git worktree` e controle de concorrência

Salve cada descrição em arquivo UTF-8 em `/tmp/.../issue.md` e crie vinculada ao `--project` (obrigatório para handoffs e `worktree`):

```bash
cd /tmp && MULTICA_WORKSPACE_ID="<workspace-id>" multica issue create \
  --title "<título>" --status "<status-inicial>" --project "<project-id>" \
  [--blocked-by "<chave>"] --description-file /tmp/.../issue.md --allow-external-file --output json
```

- **Múltiplas issues com `execution_mode: "worktree"`:**
  - **Independentes** (escopos/arquivos distintos e sem disputar portas/containers): crie em paralelo direto no status do workflow (`planning` ou `in_progress`) — cada run roda em sua própria worktree/branch.
  - **Dependentes** (ordem lógica, contrato compartilhado, colisão nos mesmos arquivos ou portas/containers): passe `--blocked-by <chave>` (repetível) já no status inicial desejado (`planning`/`in_progress`), adiando o disparo nativamente até `blockers_done`.
- **Projeto em `in_place`:** nunca dispare 2+ runs em paralelo na mesma pasta — encadeie com `--blocked-by <chave-ativa>` (incluindo `open_issues` ativas) e sugira migrar o recurso local para `worktree`.
- **Revisão:** se `workflow.auto_steps` já inclui `in_review`, **nunca** crie issue separada de revisão.

## 4. Validar disparo e reportar

1. Confira os runs iniciados (sempre de `/tmp`, nunca remova `.multica/daemon_task_context.json`):
   ```bash
   cd /tmp && MULTICA_WORKSPACE_ID="<workspace-id>" multica issue runs "<chave>" --output json
   ```
   Se o workflow já disparou run `running`/`queued`, **não** rode `multica issue assign` nem `@mention`. Ao desbloquear uma issue `blocked` por comentário, cheque `issue runs` antes de alterar status.
2. Remova os arquivos temporários em `/tmp` e responda com uma tabela: **workspace**, **projeto**, **modo** (`worktree`/`in_place`), **chave**, **título**, **status / responsável** e **execução** (`running`/`queued` ou `aguardando <chaves> via blocked-by`). Informe o fluxo real de handoffs (`workflow.auto_steps`) e confirme que nenhum arquivo de código foi alterado.
