# 🛡️ Guardian Agent — Guardião de Modelos e Roteamento

> **Squad:** Infraestrutura (não é um squad de negócio — é o sistema de governança)
> **Responsável:** Robin (executa) + Cronos (cron)
> **Script:** `crew/models/scripts/model-guardian.ps1`
> **Registry:** `crew/models/registry.json`

---

## 1. O que é o Guardian Agent

O **Guardian Agent** não é um agente como os outros (não tem SOUL.md, não conversa no Telegram). É um **sistema de governança de modelos** que:

1. **Testa periodicamente** a saúde de cada modelo no registry
2. **Atualiza roteamento** — se o modelo primário cai, ativa fallback
3. **Notifica** o Capitão quando há downgrade ou recuperação
4. **Mantém histórico** de saúde dos modelos no `health-log.ndjson`
5. **Fornece input** para decisões de upgrade/downgrade de agentes

### Arquitetura

```
┌───────────────────────────────────────────────────────────────┐
│                    Guardian Agent System                       │
├───────────────────────────────────────────────────────────────┤
│                                                               │
│  Cron (30min) ───→ model-guardian.ps1 ───→ health-report.json│
│       ↑                                      ↓                │
│       │                              registry.json (atualiza) │
│       │                                      ↓                │
│       └────── cron restart ◄── falha crítica ─┘               │
│                                                               │
│  Robin (manual) ───→ Consulta registry.json                  │
│                           ↓                                   │
│                    Escolhe modelo ótimo para a task           │
│                                                               │
└───────────────────────────────────────────────────────────────┘
```

---

## 2. Dynamic Routing Map

### Tabela de Roteamento (Task Profile → Modelos)

| Task Profile | Esforço | Primary | Fallback 1 | Fallback 2 | Fallback 3 |
|---|---|---|---|---|---|
| **quick-answer** | Low | deepseek-v4-flash | mimo-v2.5 | qwen3-coder | llama-3.1-8b |
| **format-code** | Low | deepseek-v4-flash | qwen3-coder | sonnet-4.6 | — |
| **write-test** | Medium | sonnet-4.6 | big-pickle | qwen3-coder | llama-3.3-70b |
| **daily-coding** | High | sonnet-4.6 | big-pickle | qwen3-coder | llama-3.3-70b |
| **code-review** | X-High | **opus-4.6-thinking** | sonnet-4.6 | nemotron-3-super | nemotron-3-ultra |
| **complex-architecture** | X-High | **opus-4.6-thinking** | gemini-3.1-pro-high | sonnet-4.6 | nemotron-3-ultra |
| **full-codebase-audit** | Ultracode | **opus-4.6-thinking** | gemini-3.1-pro-high | nemotron-3-ultra | mistral-large-675b |
| **medical-research** | X-High | **opus-4.6-thinking** | sonnet-4.6 | gemini-3.1-pro-high | nemotron-3-super |
| **market-analysis** | X-High | **opus-4.6-thinking** | sonnet-4.6 | mistral-large-675b | nemotron-3-ultra |
| **data-scouting** | Medium | gemini-3.5-flash | deepseek-v4-flash | gemini-2.0-flash | deepseek-chat |
| **deep-research** | Ultracode | **gemini-3.1-pro-high** | opus-4.6-thinking | nemotron-3-ultra | nemotron-3-super |
| **coordination** | High | deepseek-v4-flash | sonnet-4.6 | big-pickle | qwen3-coder |
| **creative** | Medium | sonnet-4.6 | gemini-3.5-flash | kimi-k2.6 | gemini-3.5-flash |
| **biohacking** | X-High | **opus-4.6-thinking** | gemini-3.1-pro-high | sonnet-4.6 | nemotron-3-super |

### Matriz de Decisão (Agent → Model)

| Agente | Perfil Primário | Modelo Atual | Fallback Imediato | Fallback Profundo |
|--------|----------------|-------------|-------------------|-------------------|
| 🐦 Robin | coordination | deepseek-v4-flash | sonnet-4.6 | big-pickle |
| 🧪 Dr. Chopper | medical-research | opus-4.6-thinking | sonnet-4.6 | gemini-3.1-pro-high |
| 🔬 Research Analyst | deep-research | gemini-3.1-pro-high | opus-4.6-thinking | nemotron-3-ultra |
| 📋 Protocol Manager | quick-answer | deepseek-v4-flash | big-pickle | — |
| 🥗 Nutrition Coach | medical-research | sonnet-4.6 | gemini-3.5-flash | deepseek-v4-flash |
| 🏋️ Train & Recovery | quick-answer | deepseek-v4-flash | big-pickle | — |
| 💰 Stormer | market-analysis | opus-4.6-thinking | sonnet-4.6 | mistral-large-675b |
| 🔍 Data Scout | data-scouting | gemini-3.5-flash | deepseek-v4-flash | gemini-2.0-flash |
| 🧠 Knowledge Vault | data-scouting | deepseek-v4-flash | gemini-3.5-flash | — |
| 🎯 Strategy Lab | market-analysis | sonnet-4.6 | opus-4.6-thinking | nemotron-3-ultra |
| 🛡️ Risk Sentinel | data-scouting | gemini-3.5-flash | deepseek-v4-flash | nemotron-3-nano |
| ⚡ Signal Executor | market-analysis | deepseek-v4-flash | qwen3.5-122b | — |
| 👷 Tech Lead | complex-architecture | opus-4.6-thinking | gemini-3.1-pro-high | sonnet-4.6 |
| ⌨️ Coder | daily-coding | sonnet-4.6 | big-pickle | qwen3-coder |
| 🧪 Tester | write-test | sonnet-4.6 | big-pickle | qwen3-coder |
| 👀 Code Reviewer | code-review | opus-4.6-thinking | sonnet-4.6 | nemotron-3-super |
| 🔎 Researcher | daily-coding | sonnet-4.6 | deepseek-v4-flash | — |
| 💡 Solution Scout | daily-coding | sonnet-4.6 | big-pickle | — |
| 🔧 Refinement Engineer | format-code | deepseek-v4-flash | qwen3-coder | sonnet-4.6 |
| 🧭 Navigator | creative | sonnet-4.6 | gemini-3.5-flash | kimi-k2.6 |
| 📊 Market Researcher | creative | sonnet-4.6 | gemini-3.5-flash | deepseek-v4-flash |
| 📋 Campaign Planner | creative | sonnet-4.6 | gemini-3.5-flash | kimi-k2.6 |
| 🎨 Creative Refinement | creative | sonnet-4.6 | gemini-3.5-flash | — |
| ✅ Content Reviewer | creative | sonnet-4.6 | gemini-3.5-flash | deepseek-v4-flash |
| 🧬 Bio-Hacker Lead | biohacking | opus-4.6-thinking | gemini-3.1-pro-high | sonnet-4.6 |
| 🔬 Longevity Researcher | biohacking | opus-4.6-thinking | gemini-3.1-pro-high | nemotron-3-super |
| 🧠 Neuro Architect | biohacking | sonnet-4.6 | gemini-3.1-pro-high | deepseek-v4-flash |
| ⚡ Metabolic Engineer | biohacking | sonnet-4.6 | gemini-3.5-flash | deepseek-v4-flash |
| 🧬 Epigenetics Analyst | biohacking | sonnet-4.6 | opus-4.6-thinking | nemotron-3-super |
| 🔧 Stack Integrator | biohacking | opus-4.6-thinking | sonnet-4.6 | gemini-3.1-pro-high |
| 🕐 Cronos | quick-answer | deepseek-v4-flash | — | — |
| 💡 Meta Agent | quick-answer | deepseek-v4-flash | sonnet-4.6 | — |

---

## 3. Ciclo de Vida do Guardian

### A cada 30 minutos (cron)

```
1. model-guardian.ps1 é executado (isolado)
2. Para cada task profile:
   3. Testa modelo primário (prompt "OK")
   4. Se falha: testa fallbacks em ordem
   5. Se acha fallback funcionando: registra downgrade
   6. Se NENHUM funciona: registra falha total
7. Salva health-report.json
8. Se houve downgrade:
   9. Se for recuperação (volta ao primário): notifica "✅ Recuperado"
   10. Se for downgrade novo: notifica "⚠️ Downgrade: Profile X → Model Y"
```

### Gatilhos manuais

```powershell
# Testar tudo
.\crew\models\scripts\model-guardian.ps1 -TestAll

# Testar um perfil específico
.\crew\models\scripts\model-guardian.ps1 -Profile market-analysis

# Ver último relatório
Get-Content crew\models\health-report.json | ConvertFrom-Json | ConvertTo-Json -Depth 3
```

### Gatilho de workflow

Quando um workflow (fan-out, tournament, etc.) precisa invocar agentes, Robin consulta:

```javascript
function selectModelFor(agentRole, taskComplexity) {
    const registry = loadRegistry();
    const profile = registry.profiles[agentToProfile[agentRole]];
    
    // Verificar último health report
    const health = loadHealthReport();
    const primary = health.profiles[profile].primary;
    
    if (primary.healthy) return profile.primary.model;
    
    // Se primário falhou, pegar primeiro fallback saudável
    for (const fb of profile.fallbacks_ordered) {
        const fbHealth = health.profiles[profile].fallbacks.find(f => f.model === fb.model);
        if (fbHealth?.healthy) return fb.model;
    }
    
    // Último recurso: modelo mais barato que sabemos que funciona
    return profile.fallbacks_ordered[profile.fallbacks_ordered.length - 1].model;
}
```

---

## 4. Custos e Eficiência

### Modelos por Nível de Esforço

| Esforço | Perfis | Modelo Ideal | Custo | Quando usar |
|---------|--------|-------------|-------|-------------|
| **Low** | quick-answer, format-code | deepseek-v4-flash, mimo-v2.5 | 🆓 | Tasks rotineiras, sem risco |
| **Medium** | write-test, data-scouting, creative | sonnet-4.6, gemini-3.5-flash | 🆓 | Tasks que precisam de alguma qualidade |
| **High** | daily-coding, coordination | sonnet-4.6, big-pickle | 🆓 | Codificação do dia a dia |
| **X-High** | code-review, architecture, medical, market | opus-4.6-thinking, gemini-3.1-pro-high | 🆓 | Decisões críticas, alto risco |
| **Ultracode** | full-audit, deep-research | opus-4.6-thinking, gemini-3.1-pro-high | 🆓 | Workflows orquestrados, multi-agente |

### Estratégia de Custo-Zero

**Todos os modelos são FREE.** Mas cada um tem rate limits diferentes:

| Provedor | Rate Limit | Estratégia |
|----------|-----------|------------|
| **OpenCode** | Generoso | **Tier 1** — usar para tudo que não precisa de reasoning profundo |
| **Google (direct)** | 60 req/min | **Tier 1** — usar para Gemini Flash tasks |
| **Antigravity Proxy** | Rate limits por conta (agressivos) | **Tier 2** — reservar para tasks X-High/Ultracode |
| **NVIDIA NIM** | ~100 req/min | **Tier 3** — usar para modelos gigantes (550B, 675B) |
| **OpenRouter** | Variável (alguns 429) | **Tier 3** — último recurso |

### Regra de Ouro

> **Não use Claude Opus ou Gemini Pro High para perguntar que horas são.**
> 
> A cada 100 chamadas de API:
> - 70 devem ir para modelos Flash/DeepSeek (low-medium effort)
> - 20 para Sonnet/Big Pickle (high effort)
> - 10 para Opus/Gemini Pro (x-high/ultracode)
>
> Isso maximiza disponibilidade dos rate limits do antigravity.

---

## 5. Cron Jobs

### Model Guardian (a cada 30 min)

```powershell
# Verificar saúde e atualizar roteamento
.\crew\models\scripts\model-guardian.ps1

# Se detectar falha total em profile crítico → notificar
```

### Lista consolidada de crons relevantes

| Cron | Intervalo | O que faz |
|------|-----------|-----------|
| `model-guardian` | 30 min | Testa saúde dos modelos, atualiza registry |
| `antigravity-proxy-watchdog` | 30 min | Verifica proxy 8081 |
| `health-squad-weekly` | Seg 08:00 | Pesquisa semanal LIF-8 |
| `deep-research-workflow` | Sob demanda | Workflow de pesquisa multi-angle |

---

## 6. Tratamento de Falhas

### Cenário 1: Antigravity em rate limit

```
Ação: Todas as tasks que usariam Opus/Sonnet
       são redirecionadas para fallbacks:
  - Opus → Nemotron-3-Ultra 550B (NVIDIA/OpenRouter)
  - Sonnet → Big Pickle (OpenCode)
  - Gemini Pro → Gemini 2.0 Flash (Google direct)

Notificação: "⚠️ Antigravity rate limited. 
              Modelos fallback ativados para perfis X, Y, Z."
```

### Cenário 2: OpenCode fora do ar

```
Ação: Todas as tasks DeepSeek/Big Pickle
       são redirecionadas para:
  Google Gemini 2.0 Flash (via direct API)

Notificação: "⚠️ OpenCode indisponível. 
              Rotas redirecionadas para Google Gemini."
```

### Cenário 3: Falha total (nenhum modelo responde)

```
Ação: Guardian tenta rota de emergência:
  openrouter/free (roteador free automático)

Se falhar também:
  1. Pára todos os workflows automáticos
  2. Notifica Capitão via Telegram
  3. Aguarda instruções
```

---

## 7. Histórico e Evolução

### Health Log (formato NDJSON)

```json
{"timestamp":"2026-06-11T00:50:00-03:00","all_healthy":true,"downgrades":0,"profiles_tested":14}
{"timestamp":"2026-06-11T01:20:00-03:00","all_healthy":true,"downgrades":0,"profiles_tested":14}
{"timestamp":"2026-06-11T01:50:00-03:00","all_healthy":false,"downgrades":2,"profiles_tested":14}
```

### Quando adicionar um novo modelo ao registry

1. Testar manualmente com `model-guardian.ps1 -Profile <name>`
2. Se funcionar: adicionar ao `registry.json` no array de fallbacks
3. Se for melhor que o primário atual: trocar o primário

### Quando remover um modelo

1. 3 falhas consecutivas no health check
2. Guardian marca como `unhealthy`
3. Após 24h sem recuperação: remove do registry (move para `registry-deprecated.json`)
