# 🧩 Workflow Patterns — Adaptação para OpenClaw + MultiCA

Cada pattern é apresentado com:
- **Conceito** — o que é (do paper Anthropic)
- **Adaptação OpenClaw** — como implemento com sessions_spawn
- **Adaptação MultiCA** — como o squad orquestrador usa
- **JSON Schema** — formato do workflow definition
- **Exemplo** — cenário real do Bando

---

## 1. Fan-out-and-synthesize

### Conceito
Split a job into many small steps, run an agent on each with its own clean context so they do not cross-contaminate, then merge their structured outputs in a synthesize step that waits for all of them.

### Adaptação OpenClaw (Robin)

```mermaid
sequenceDiagram
    Robin->>+Agent1: sessions_spawn(angle1)
    Robin->>+Agent2: sessions_spawn(angle2)
    Robin->>+Agent3: sessions_spawn(angle3)
    Robin->>+Agent4: sessions_spawn(angle4)
    Note over Robin: sessions_yield()
    Agent1-->>-Robin: resultado
    Agent2-->>-Robin: resultado
    Agent3-->>-Robin: resultado
    Agent4-->>-Robin: resultado
    Robin->>Robin: sintetiza tudo
    Robin->>User: relatório final
```

**Implementação:**
```javascript
// Workflow JSON
{
  "id": "deep-research",
  "phases": [{
    "pattern": "fan-out-and-synthesize",
    "agents": [
      { "task": "Pesquisa ângulo A sobre <tópico>" },
      { "task": "Pesquisa ângulo B sobre <tópico>" },
      { "task": "Pesquisa ângulo C sobre <tópico>" }
    ],
    "synthesize": true,
    "synthesizeInstruction": "Combine os 3 resultados em um relatório coeso"
  }]
}
```

**Uso no OpenClaw:**
```powershell
# Robin lê o JSON e executa:
# 1. Spawn N subagentes em paralelo
# 2. sessions_yield() aguarda todos
# 3. Sintetiza no contexto principal
# 4. Salva resultado em workflows/output/
```

### Adaptação MultiCA (Squads)

```javascript
// MultiCA API - Squad Orchestrator
POST /api/squads/{squadId}/workflow
{
  "pattern": "fan-out",
  "agents": [
    { "agent_id": "bae9b6f4", "task": "...", "tools": ["search", "read"] },
    { "agent_id": "c6db5a7a", "task": "...", "tools": ["search", "read"] }
  ],
  "synthesize": {
    "agent_id": "5d7da249", // Health Squad
    "instruction": "Combine results"
  }
}
```

---

## 2. Adversarial Verification

### Conceito
For every agent that produces a result, run a separate agent whose job is to challenge that result against a rubric. This counters the model's tendency to trust its own output.

### Adaptação OpenClaw (Robin)

```mermaid
sequenceDiagram
    Robin->>+Produtor: Gera análise
    Produtor-->>-Robin: draft
    Robin->>+Revisor: Desafia o draft
    Revisor-->>-Robin: críticas + gaps
    Robin->>Robin: incorpora feedback
    Robin->>User: versão final
```

**Workflow JSON:**
```json
{
  "id": "analise-critica",
  "phases": [{
    "pattern": "adversarial-verification",
    "producer": { "task": "Analise <tópico> em profundidade" },
    "reviewer": { "task": "Desafie cada claim da análise. Aponte gaps, vieses, falhas lógicas. Use o rubric: evidência? fonte? contra-argumento?" },
    "merge": true
  }]
}
```

**Chave:** O revisor NUNCA vê o resultado do produtor como "verdade" — ele recebe o texto e uma instrução de desafiar.

### Adaptação MultiCA (Squads)

- Squad cria issue no MultiCA com `type: "adversarial-review"`
- Dois agentes recebem a task: um produz, outro revisa
- Review é armazenado como `review_status` na issue
- Se falhar, terceiro agente desempata

---

## 3. Classify-and-act

### Conceito
A classifier agent decides the type of each item, then routes it to a different agent or behavior.

### Adaptação OpenClaw

```json
{
  "id": "triage-tickets",
  "phases": [{
    "pattern": "classify-and-act",
    "classifier": {
      "task": "Classifique cada item em: [suporte, feature, bug, duvida]"
    },
    "routes": {
      "suporte": { "agent_task": "Responda ticket de suporte" },
      "feature": { "agent_task": "Analise viabilidade da feature" },
      "bug":     { "agent_task": "Diagnostique o bug" },
      "duvida":  { "agent_task": "Esclareça a dúvida" }
    }
  }]
}
```

### Adaptação MultiCA

- Squad Navigator classifica
- Roteia para agente especializado dentro do squad
- Cada rota tem tools diferentes

---

## 4. Generate-and-filter

### Conceito
Generate many candidate ideas, then filter them by a rubric or verification, dedupe near-duplicates, and return only the highest-quality survivors.

### Adaptação OpenClaw

```json
{
  "id": "brainstorm-names",
  "phases": [{
    "pattern": "generate-and-filter",
    "generator": { "task": "Gere 20 ideias criativas para <tema>", "count": 3 },
    "agents_per_run": 3,
    "filter": {
      "dedupe": true,
      "rubric": "Relevância (1-5), Originalidade (1-5), Clareza (1-5)",
      "top_k": 5
    }
  }]
}
```

---

## 5. Tournament

### Conceito
Have N agents each attempt the same task with a different approach, then have judge agents compare them pairwise until one wins.

### Adaptação OpenClaw

```json
{
  "id": "ranking-resumes",
  "phases": [{
    "pattern": "tournament",
    "contestants": [
      { "task": "Avalie currículo <path> pelo ângulo técnico" },
      { "task": "Avalie currículo <path> pelo ângulo cultural" },
      { "task": "Avalie currículo <path> pelo ângulo de growth" }
    ],
    "judges": [
      { "task": "Compare resultado A vs B. Qual é melhor? Por quê?" },
      { "task": "Compare vencedor(A,B) vs C. Qual é melhor?" }
    ],
    "pairwise": true
  }]
}
```

---

## 6. Loop-until-done

### Conceito
For tasks with an unknown amount of work, keep spawning agents until a stop condition is met.

### Adaptação OpenClaw

```json
{
  "id": "exhaustive-audit",
  "phases": [{
    "pattern": "loop-until-done",
    "agent_task": "Examine <path>. Reporte issues encontradas.",
    "stop_conditions": [
      { "type": "no_new_findings", "rounds": 2 },
      { "type": "max_rounds", "value": 10 }
    ],
    "accumulate": "all_findings",
    "summary": true
  }]
}
```

---

## Composição de Patterns

Os patterns NÃO são mutuamente exclusivos. Exemplos reais:

| Workflow | Composição |
|----------|-----------|
| Deep Research | Fan-out → Adversarial verify → Synthesize |
| Bug Sweep | Classify → Fan-out fixes → Tournament ranking |
| Memory Consolidation | Fan-out (por mês) → Generate summary → Filter important |
| Resume Screening | Tournament → Adversarial verify top 10 |

---

## Boas Práticas

1. **Sempre adversarial** — todo produtor tem revisor
2. **Contexto limpo** — cada subagent recebe só o que precisa
3. **Resultado no arquivo, não no chat** — `workflows/output/` para artefatos
4. **Gate humano** — `reviewPolicy: always` até provar confiabilidade
5. **Token budget** — workflow grande, usar modelo mais barato nos workers, Opus só nos reviewers/judges
