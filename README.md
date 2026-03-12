# NetSuite Expert Plugin v2.1 for Claude Code

> Plugin completo de desenvolvimento NetSuite para Claude Code — 14 agentes, 24 skills, 5 comandos slash, 5 hooks automatizados. Baseado no **SAFE Guide v2026.1**.

## Instalação Rápida

### Método 1: Via `--plugin-dir`
```bash
cd /seu/projeto-netsuite
claude --plugin-dir /caminho/para/pluginnetsuitev2/netsuite-expert
```

### Método 2: Via marketplace local
```bash
# Dentro do Claude Code:
/plugin marketplace add ./pluginnetsuitev2/netsuite-expert
/plugin install netsuite-expert
```

### Método 3: Via settings.json (permanente)
```json
{
  "plugins": {
    "directories": ["/caminho/para/pluginnetsuitev2/netsuite-expert"]
  }
}
```

> **IMPORTANTE:** O caminho deve apontar para a pasta `netsuite-expert/` que contém `.claude-plugin/plugin.json`.

---

## O Que o Plugin Faz

### Antes (sem plugin)
- Claude escreve código direto sem perguntar
- Não calcula custo de governança
- Pode usar campos SuiteQL inexistentes
- Não gera XML de deployment
- Não verifica compliance com SAFE Guide

### Depois (com plugin)
1. Claude ativa `netsuite-brainstorming` → faz perguntas inteligentes antes de codificar
2. Propõe design com estimativa de governança
3. Cria plano com tarefas bite-sized
4. Implementa tarefa por tarefa com verificação
5. Stop hook verifica automaticamente se `/verify-deploy` foi rodado
6. PostToolUse hook valida convenções SuiteScript em cada arquivo salvo
7. Apresenta opções de deploy (Sandbox/Production)

---

## Comandos Slash

| Comando | Ativa | Quando Usar |
|---------|-------|-------------|
| `/brainstorm` | `netsuite-brainstorming` | Início de qualquer feature nova |
| `/write-plan` | `writing-plans` | Após aprovação do design |
| `/execute-plan` | `executing-plans` | Quando quer implementar o plano |
| `/verify-deploy` | `verification-before-deploy` | Antes de dizer "pronto" |
| `/debug` | `systematic-debugging` | Qualquer erro ou bug |

---

## Workflow Principal

```
/brainstorm → /write-plan → /execute-plan → review → /verify-deploy → deploy
```

---

## Estrutura do Plugin

```
netsuite-expert/
├── .claude-plugin/
│   ├── plugin.json          ← Manifest principal
│   ├── skills/              ← 24 skills (13 workflow + 11 domínio)
│   ├── agents/              ← 14 agentes especializados
│   ├── hooks/               ← 5 hooks automatizados
│   └── commands/            ← 5 comandos slash
└── CLAUDE.md                ← Regras e Iron Laws
```

---

## Skills Disponíveis (24)

### Workflow
- `netsuite-brainstorming` — Sessão socrática de design
- `writing-plans` — Plano de implementação detalhado
- `executing-plans` — Implementação em batches com checkpoints
- `subagent-driven-development` — Tarefas paralelas com review automático
- `netsuite-tdd` — TDD com Jest e mocks N/*
- `verification-before-deploy` — Checklist de 7 pontos pré-deploy
- `finishing-deployment` — Opções de deploy estruturadas
- `requesting-code-review` — Solicitar code review
- `receiving-code-review` — Processar feedback técnico
- `systematic-debugging` — Debugging em 4 fases
- `dispatching-parallel-agents` — Execução paralela
- `writing-skills` — Criar novas skills
- `using-netsuite-expert` — Meta-skill (auto-injetada)

### Domínio
- `create-script` — Qualquer tipo SuiteScript 2.1
- `create-search` — Saved Searches + SuiteQL
- `create-pdf` — Templates PDF Advanced
- `create-integration` — RESTlet + cliente externo
- `create-record-xml` — Custom Record SDF XML
- `create-suiteapp` — SuiteApp completo
- `fix-problem` — Correções cirúrgicas
- `debug-error` — Diagnóstico de erros
- `review-code` — Review completo de qualidade
- `review-governance` — Análise de governança
- `netsuite-ai-compliance` — Validação de segurança AI

---

## Agentes (14)

| Agente | Modelo | Especialidade |
|--------|--------|---------------|
| `suitescript-architect` | opus | Arquitetura e design complexo |
| `netsuite-planner` | opus | Planejamento estratégico |
| `ai-specialist` | opus | Integração AI/ML, compliance |
| `governance-optimizer` | sonnet | Otimização de governança |
| `search-specialist` | sonnet | N/search, SuiteQL |
| `integration-engineer` | sonnet | RESTlets, OAuth, APIs |
| `ui-builder` | sonnet | Suitelets, Client Scripts, PDF |
| `netsuite-tester` | sonnet | TDD, Jest, mocks N/* |
| `netsuite-reviewer` | sonnet | Code review enterprise |
| `spec-reviewer` | sonnet | Conformidade com spec |
| `quality-reviewer` | sonnet | 8 dimensões de qualidade |
| `suiteapp-deployer` | sonnet | SDF, CI/CD, deploy |
| `netsuite-debugger` | sonnet | Diagnóstico, monitoramento |
| `fix-problem-agent` | sonnet | Correções mínimas |

---

## Iron Laws

1. **SuiteQL FIRST** — sempre N/query antes de N/search
2. **NO re-save em afterSubmit** — causa loop infinito
3. **VERIFY antes de "done"** — /verify-deploy obrigatório
4. **SuiteScript 2.1 ONLY** — @NApiVersion 2.1, const/let
5. **Governança** — sempre 20% de margem
6. **AI Compliance** — quota + sanitize + validate + human-in-the-loop

---

## Guia Completo

Veja o [Guia do Usuário completo](netsuite-expert/CLAUDE.md) para todas as regras, Iron Laws, e referências.
