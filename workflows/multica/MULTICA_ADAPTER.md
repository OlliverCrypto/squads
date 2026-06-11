# 🌐 MultiCA Workflow Adapter

> Como os squads orquestrados no MultiCA podem usar os 6 patterns de workflow.

## Arquitetura

No MultiCA, a orquestração acontece via **issues na API**:

```
MultiCA Workflow Engine
├── POST /api/issues → cria task para agente
├── GET /api/issues/{id} → status + resultado
├── GET /api/agents → lista agentes disponíveis
└── POST /api/workspaces/{wsId}/workflow → executa workflow composto
```

### Diferença crucial: OpenClaw vs MultiCA

| Aspecto | OpenClaw (Robin) | MultiCA (Squads) |
|---------|-----------------|------------------|
| Primitivo | `sessions_spawn` | `POST /api/issues` |
| Isolamento | Contexto de subagent | Issue separada |
| Concorrência | Runtime gerencia | Daemon + fila de tasks |
| Resultado | Output do subagent | `output_bytes` da task |
| Persistência | Effêmero (cleanup=keep salva arquivos) | Issues persistem no banco |

## Pattern 1: Fan-out-and-synthesize (MultiCA)

```powershell
# Script de orquestração para MultiCA
# 1. Criar N issues em paralelo
$agents = @(
    @{agent_id="bae9b6f4"; task="Pesquisar ângulo A"},
    @{agent_id="c6db5a7a"; task="Pesquisar ângulo B"},
    @{agent_id="..."; task="Pesquisar ângulo C"}
)

foreach ($a in $agents) {
    $body = @{
        workspace_id = $wsId
        agent_id = $a.agent_id
        title = "Workflow: $taskName - $($a.task)"
        description = $a.task
    } | ConvertTo-Json
    Invoke-RestMethod -Uri "$baseUrl/api/issues" -Method Post -Body $body
}

# 2. Aguardar todas completarem
do {
    Start-Sleep -Seconds 5
    $allDone = ($issues | ForEach-Object {
        $status = Invoke-RestMethod -Uri "$baseUrl/api/issues/$($_.id)" -Method Get
        $status.status -eq "completed"
    }) -notcontains $false
} while (-not $allDone -and $attempts++ -lt 30)

# 3. Coletar resultados e sintetizar
foreach ($issue in $issues) {
    $result = Invoke-RestMethod -Uri "$baseUrl/api/issues/$($issue.id)" -Method Get
    $allResults += @{agent=$issue.agent_id; output=$result.output}
}

# 4. Issue de síntese
$synthBody = @{
    workspace_id = $wsId
    agent_id = "synthesizer-agent-id"
    title = "Síntese: $taskName"
    description = "Combine: $allResults"
} | ConvertTo-Json
Invoke-RestMethod -Uri "$baseUrl/api/issues" -Method Post -Body $synthBody
```

## Pattern 2: Adversarial Verification (MultiCA)

```json
// Workflow MultiCA: adversarial review
{
  "pattern": "adversarial-verification",
  "phases": [
    {
      "step": 1,
      "type": "produce",
      "agent_id": "bae9b6f4",
      "task": "Produza análise detalhada de {protocolo_hormonal}"
    },
    {
      "step": 2,
      "type": "review",
      "agent_id": "c6db5a7a",
      "task": "REVIEW: Desafie cada claim da análise. Verifique: fontes? evidências? contra-argumentos? Use este rubric: {rubric_adversarial}",
      "dependencies": ["step-1"]
    },
    {
      "step": 3,
      "type": "merge",
      "agent_id": "5d7da249",
      "task": "Incorpore o feedback do revisor na análise final. Salve como versão 2.0.",
      "dependencies": ["step-2"]
    }
  ]
}
```

## Pattern 3: Tournament (MultiCA)

```json
{
  "pattern": "tournament",
  "contestants": [
    { "agent_id": "agent-1", "approach": "Análise técnica" },
    { "agent_id": "agent-2", "approach": "Análise de risco" },
    { "agent_id": "agent-3", "approach": "Análise de oportunidade" }
  ],
  "judges": [
    { "agent_id": "judge-1", "pair": [0, 1] },
    { "agent_id": "judge-2", "pair": [2, "winner-of-1"] }
  ]
}
```

## Pattern 4: Classify-and-act (MultiCA)

Útil para o **Squad Navigator** da Agência WEB/Marketing rotear demandas:

```json
{
  "pattern": "classify-and-act",
  "classifier_agent": "5b43cb26-navigator",
  "routes": {
    "campanha": { "squad": "5b43cb26", "agent": "Campaign Planner" },
    "pesquisa": { "squad": "5b43cb26", "agent": "Market Researcher" },
    "criativo": { "squad": "5b43cb26", "agent": "Creative Refinement" },
    "revisao":  { "squad": "5b43cb26", "agent": "Content Reviewer" }
  }
}
```

## Pattern 5: Generate-and-filter (MultiCA)

Para o **QuantMind Team** gerar estratégias de trade e filtrar:

```json
{
  "pattern": "generate-and-filter",
  "generator_agents": [
    "Data Scout", "Knowledge Vault", "Strategy Lab"
  ],
  "generation_task": "Gere 5 estratégias de trading baseadas em {dados}",
  "filter": {
    "agent": "Risk Sentinel",
    "rubric": "Risco (1-5), Retorno (1-5), Consistência (1-5)",
    "min_score": 10,
    "top_k": 3
  }
}
```

## Pattern 6: Loop-until-done (MultiCA)

Para **auditorias exaustivas** ou **pesquisas contínuas**:

```json
{
  "pattern": "loop-until-done",
  "agent": "Code Reviewer",
  "task": "Examine {path} e reporte issues",
  "accumulator": "issue-list",
  "stop_conditions": [
    { "type": "no_new_findings", "rounds": 2 },
    { "type": "max_agents", "value": 20 }
  ],
  "per_round": 5
}
```

## Workflow Composto: Exemplo Real

### Análise Completa de Mercado (QuantMind)

```json
{
  "id": "analise-mercado-semanal",
  "phases": [
    {
      "name": "Coleta de dados",
      "pattern": "fan-out",
      "agents": [
        "Data Scout → buscar notícias crypto",
        "Data Scout → buscar dados macro",
        "Data Scout → buscar trades políticos"
      ]
    },
    {
      "name": "Geração de estratégias",
      "pattern": "generate-and-filter",
      "generators": ["Knowledge Vault", "Strategy Lab", "Signal Executor"],
      "top_k": 5
    },
    {
      "name": "Verificação adversária",
      "pattern": "adversarial",
      "reviewer": "Risk Sentinel",
      "rubric": "risco_retorno_consistencia"
    },
    {
      "name": "Ranking final",
      "pattern": "tournament",
      "judge": "Stormer"
    }
  ]
}
```

## API Router para MultiCA

```powershell
# workflows/multica/workflow-router.ps1
# Roteia um workflow JSON para execução no MultiCA

function Invoke-MultiCAWorkflow {
    param(
        [string]$WorkflowFile,
        [string]$BaseUrl = "http://localhost:8080",
        [string]$Token = $env:MULTICA_TOKEN,
        [string]$WorkspaceId = $env:MULTICA_WS
    )

    $workflow = Get-Content $WorkflowFile | ConvertFrom-Json
    $headers = @{ "Authorization" = "Bearer $Token" }

    foreach ($phase in $workflow.phases) {
        Write-Host "Executing phase: $($phase.name) [$($phase.pattern)]"

        switch ($phase.pattern) {
            "fan-out" {
                foreach ($agent in $phase.agents) {
                    $issue = @{
                        workspace_id = $WorkspaceId
                        agent_id = $agent.agent_id
                        title = "$($workflow.id) - $($phase.name)"
                        description = $agent.task
                        type = "workflow"
                    } | ConvertTo-Json

                    $result = Invoke-RestMethod -Uri "$BaseUrl/api/issues" `
                        -Method Post -Headers $headers -Body $issue -ContentType "application/json"
                    Write-Host "  Created issue: $($result.id)"
                }
            }
        }
    }
}
```

## Integração com Robin

Robin pode invocar workflows no MultiCA via:

1. **Direto (API):** Chamadas HTTP para `localhost:8080/api/issues`
2. **Via ferramentas MultiCA:** `multica__create_chat_session` + `multica__send_chat_message`
3. **Híbrido:** Robin orquestra o workflow OpenClaw para as partes que exigem resposta em tempo real, e delega ao MultiCA as tarefas batch/pesadas

### Matriz de Decisão

| Característica | OpenClaw (Robin) | MultiCA (Squads) |
|---------------|-------------------|-------------------|
| Resposta em tempo real | ✅ | ❌ (daemon polling) |
| Tarefas complexas/pesadas | ⚠️ (contexto limitado) | ✅ (isolado) |
| Múltiplos agentes | ✅ sessions_spawn | ✅ issues + daemon |
| Persistência | Arquivos locais | Banco de dados |
| Revisão humana | ✅ direta via chat | Via issues |
| Skills reutilizáveis | ✅ skill_workshop | agent-scoped skills |
