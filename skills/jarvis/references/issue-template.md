# Modelos de descrição de issue

Use em **português do Brasil**. O título deve ser curto e dizer o resultado esperado, não a solução. Escolha o modelo conforme o status inicial do workflow automático.

---

## Modelo A — Spec Fechada (`--status in_progress` ou bug direto ao executor)

Use para tasks simples/fechadas (docs, ajuste pontual de UI, fix localizado) ou bugs já confirmados.

```markdown
## Objetivo

<Uma frase: o que muda quando esta issue for concluída.>

## Contexto

- **Repositório / destino:** `<repo-url>` (base `main`; modo `worktree` ou `in_place`).
- **Estado atual e lacuna concreta:** <arquivos/linhas relevantes, comportamento atual ou sintoma exato + comando que falha — para bugs, não entregue o diagnóstico pronto se o agente usar `diagnosing-bugs`>.
- **Ressalvas:** <glossário/termos canônicos, acoplamentos ou dependências com outras issues>.

## Critérios de aceite

1. <Mudança observável com caminho/nome de arquivo.>
2. <Casos obrigatórios, limites e comportamentos de erro.>
3. <Comandos reais de verificação pertinentes apenas aos subprojetos/arquivos tocados.>
4. Registrar como comentário na issue os comandos executados, resultado observado, branch, SHA, link da PR e decisões em aberto.

## Fora de escopo

- <O que não alterar, evitando sobreposição com outras issues.>
```

---

## Modelo B — Enxuta para Planejamento (`--status planning`)

Use para features médias/complexas, multi-camada, mudanças de schema/contrato/auth ou escopo aberto. **Não escreva plano técnico detalhado** — deixe a investigação de arquivos e desenho arquitetural para o agente de `planning`.

```markdown
## Objetivo

<Uma frase clara do valor/comportamento entregue ao usuário.>

## Contexto e Restrições

- **Repositório / projeto:** `<repo-url>` (`GLOSSARY.md` / `docs/adr/` / `docs/api-endpoints.md` quando existirem).
- **Requisitos e restrições de domínio:** <regras de negócio, termos obrigatórios, segurança/privacidade ou limites conhecidos>.
- **Dependências / escopo compartilhado:** <outras issues relacionadas ou "nenhuma">.

## Critérios de aceite

1. <Comportamento verificável de ponta a ponta (sem fatiar backend/front isoladamente).>
2. <Casos de borda, permissões e mensagens/estados de erro esperados.>
3. <Evidência esperada (testes/build dos subprojetos tocados; screenshot se houver mudança visual) + comentário final com branch, SHA e PR.>

## Fora de escopo

- <O que fica explicitamente fora desta entrega.>
```

---

## Notas rápidas

- **Fatiamento vertical:** prefira entregas ponta a ponta verificáveis sozinhas; nunca quebre uma mesma tela/feature em `backend` + `frontend` separados quando dependem um do outro.
- **Consistência (`Critérios × Fora de escopo × Predecessoras`):** nada exigido nos critérios pode estar proibido no fora de escopo (diferencie `dependencies` de runtime vs `devDependencies`); todo pré-requisito assumido de outra issue deve estar explícito nela ou já existir no disco.
- **Projeto local novo sem GitHub:** informe o caminho absoluto de destino e oriente a primeira issue a rodar `git init` local + commit local por issue (sem remote/push); use `sha256sum` + `stat` apenas quando não houver `.git`.
- **Auditoria de segurança avulsa:** informe escopo (caminhos), perfil (`quick`/`standard`/`deep`), ref de origem e skill `security-audit`.
