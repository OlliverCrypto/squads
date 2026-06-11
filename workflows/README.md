# 🏴‍☠️ Workflow System — Bando Orchestrator

> Patterns de orquestração adaptados do Claude Code Dynamic Workflows para nosso stack **OpenClaw + MultiCA**.

## Filosofia

Abstraímos os patterns do paper da Anthropic (Jun/2026) e implementamos usando nossos primitivos:

| Primitivo Claude Code | Nosso Equivalente |
|----------------------|--------------------|
| `subagent()` | `sessions_spawn()` |
| `concurrent limit` | `sessions_yield()` + aguardar eventos |
| `worktree isolation` | Contexto isolado de subagent |
| `script como artefato` | `workflows/*.json` + `runner.ps1` |
| `/deep-research` | `workflows/deep-research.json` |
| Skill Bundled | `workflows/*.json` + cron |
| Ultracode | Tag `[workflow]` no prompt |
| `--allowlist` | Tools allow do subagent |

## Camadas

```
┌──────────────────────────────────────────┐
│           Robin (Orquestrador)           │
│   Lê workflow.json → executa fases       │
├──────────────────────────────────────────┤
│         sessions_spawn layer             │
│   Subagentes isolados, paralelos         │
├──────────────────────────────────────────┤
│         skill_workshop layer             │
│   Padrões de sucesso → skills duráveis   │
├──────────────────────────────────────────┤
│         MultiCA API layer                │
│   Squads orquestrados via API            │
└──────────────────────────────────────────┘
```

## Patterns Implementados

1. **Fan-out-and-synthesize** — Divide trabalho em N pedaços paralelos, junta
2. **Adversarial verification** — Produtor + revisor independente
3. **Classify-and-act** — Classifica, roteia para agente especializado
4. **Generate-and-filter** — Gera N opções, filtra melhores
5. **Tournament** — N agentes mesma tarefa, juíz compara
6. **Loop-until-done** — Roda até condição de parada

## Como usar

### Trigger manual:
```
Incluir "[workflow]" no prompt → Robin inicia orquestração
```

### Trigger automático (cron):
```json
{
  "name": "deep-research-semanal",
  "schedule": { "kind": "cron", "expr": "0 8 * * 1", "tz": "America/Sao_Paulo" }
}
```

### Workflow salvo como skill:
```bash
skill_workshop create \
  --name "deep-research" \
  --description "Fan-out research with adversarial verification"
```
