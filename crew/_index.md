# 🏴‍☠️ Mapa da Tripulação — Bando Autônomo

> _"Cada um sabe seu posto, mas todos remam pro mesmo destino."_

## Estrutura de Comando

```
👑 ROBIN (CEO / Orquestradora)
│
├── 🧪 Health Squad (Dr. Chopper)
│   ├── 📋 Health Protocol Manager — Cadência hormonal
│   ├── 🔬 Health Research Analyst — Evidências multilíngue
│   ├── 🥗 Health Nutrition Coach — Dieta e nutrição
│   └── 💪 Health Train & Recovery — Treino e recuperação
│
├── 💰 Agente Financeiro
│   ├── Criptomoedas e DeFi
│   ├── Gestão de risco
│   ├── Análise de investimentos
│   └── 📊 QuantMind Team (supervisionado)
│       ├── 📡 Data Scout — Coleta de dados
│       ├── 🗃️ Knowledge Vault — Base de conhecimento
│       ├── 📈 Strategy Lab — Pesquisa de fatores
│       ├── 🛡️ Risk Sentinel — Monitoramento de risco
│       └── ⚡ Signal Executor — Execução de sinais
│
├── 🕐 Scheduler Agent (Agenda Geral)
│   ├── Briefing matinal — consulta TODOS os agentes
│   ├── Lembretes de medicação e suplementos
│   ├── Compromissos (aulas, reuniões, consultas, audiências)
│   ├── Cobranças e confirmações
│   └── Diário de bordo + resumo noturno
│
├── 💡 Meta Agent (Auto-Improvement)
│   ├── Revisão semanal do sistema
│   ├── Propostas de melhorias
│   └── Sugestão de novos agentes
│
├── 🧬 Bio-Hacking & Healthcare (🧬 Bio-Hacker Lead)
│   ├── 🔬 Longevity Researcher — Longevidade e anti-aging
│   ├── 🧠 Neuro Architect — Performance cognitiva
│   ├── ⚡ Metabolic Engineer — Metabolismo e HRV
│   ├── 🧬 Epigenetics Analyst — Metilação e SNPs
│   ├── 📋 Stack Integrator — Integração de protocolos
│   └── 🧪 Health Squad (Dr. Chopper — projeto cliente: protocolo Olliver)
│
├── 🌐 Agência WEB/Marketing (🧭 Navigator)
│   ├── 🔍 Market Researcher — Tendências e concorrência
│   ├── 📊 Campaign Planner — Campanhas e calendário
│   ├── 🎨 Creative Refinement — CRO e A/B testing
│   └── ✅ Content Reviewer — Quality gates de conteúdo
│
├── 🏭 Fábrica de Software (👨‍💻 Tech Lead)
│   ├── 🗺️ Software Planner — Backlog e milestones
│   ├── 💻 Coder — Implementação TDD
│   ├── 🧪 Tester — QA e testes
│   ├── 🔬 Software Researcher — Arquiteturas e patterns
│   ├── 🔎 Solution Scout — Soluções prontas e reuso
│   ├── ✅ Code Reviewer — Qualidade e segurança
│   └── 🛠️ Refinement Engineer — Performance e refactoring
│
├── 🕐 Scheduler Agent (Agenda Geral)
│   ├── Briefing matinal — consulta TODOS os agentes
│   ├── Lembretes de medicação e suplementos
│   ├── Compromissos (aulas, reuniões, consultas, audiências)
│   ├── Cobranças e confirmações
│   └── Diário de bordo + resumo noturno
│
├── 💡 Meta Agent (Auto-Improvement)
│   ├── Revisão semanal do sistema
│   ├── Propostas de melhorias
│   └── Sugestão de novos agentes
│
└── 🔬 Agente de Pesquisa (planejado, integrado à Fábrica)
    ├── Web scraping e papers
    └── Síntese de conhecimento
```

## Como Funciona

| Papel | Quem | Modelo | Custo |
|-------|------|--------|-------|
| 🐦 Orquestração | **Robin** | `opencode/big-pickle` | 🆓 |
| 🕐 Briefings, Lembretes | **Cronos** | `kilocode/mimo-v2-pro:free` | 🆓 |
| 🧪 Tarefas de Saúde | **Chopper** | `antigravity-proxy/claude-sonnet-4-6` | 🆓 → 💵 fallback |
| 💰 Tarefas Financeiras | **Stormer** (sup. QuantMind Team) | `antigravity-proxy/claude-sonnet-4-6-thinking` | 🆓 → 💵 fallback |
| 💡 Auto-Improvement | **Meta** | `antigravity-proxy/gemini-3-flash` | 🆓 |
| 📡 Data Scout | **QuantMind** | `gemini-3-flash` | 🆓 |
| 🗃️ Knowledge Vault | **QuantMind** | `opencode/deepseek-v4-flash-free` | 🆓 |
| 📈 Strategy Lab | **QuantMind** | `claude-sonnet-4-6-thinking` | 🆓 |
| 🛡️ Risk Sentinel | **QuantMind** | `gemini-3-flash` | 🆓 |
| ⚡ Signal Executor | **QuantMind** | `opencode/deepseek-v4-flash-free` | 🆓 |
| 🌐 Marketing | **Navigator** (sup. 4 agentes) | `claude-sonnet-4-6` | 🆓 |
| 🏭 Software | **Tech Lead** (sup. 7 agentes) | `claude-sonnet-4-6-thinking` | 🆓 |
| Propostas de melhoria | Qualquer agente | Via `improvements/proposals/` | — |

**Estratégia de Custo:** Modelos Antigravity (grátis) são a camada principal. OpenRouter pago (~$12-15/mês estimado) entra apenas como fallback quando o proxy está indisponível ou a tarefa exige o melhor raciocínio possível.

## Regras do Bando

1. **Robin é o gatekeeper** — nenhum agente é criado sem aprovação dela e do Olliver
2. **Tudo escrito** — decisões, propostas, atas vão pra arquivos, não pra "memória de bolso"
3. **Memória compartilhada** — `crew/knowledge/shared-context.md` é a verdade única
4. **Custo zero** — usamos modelos gratuitos e ferramentas nativas do OpenClaw
5. **Melhoria contínua** — o Meta Agent questiona tudo periodicamente

## Sistema de Pastas

```
crew/
├── _index.md              ← Você está aqui
├── agents/                ← Definições de cada agente
│   ├── health-agent.md
│   ├── finance-agent.md
│   ├── scheduler-agent.md
│   ├── meta-agent.md
│   ├── quant-team/             ← QuantMind Team (Finanças Quantitativas)
│   ├── health-squad/           ← Health Squad (Saúde Integrada)
│   ├── marketing-team/         ← 🌐 Agência WEB/Marketing (NOVO)
│   ├── software-team/          ← 🏭 Fábrica de Software (NOVO)
│   ├── souls/                  ← Alma e personalidade de cada um
│   │   ├── robin-soul.md
│   │   ├── chopper-soul.md
│   │   ├── stormer-soul.md
│   │   └── meta-soul.md
│   ├── quant-team/
│   │   ├── _index.md
│   │   ├── data-scout.md
│   │   ├── knowledge-vault.md
│   │   ├── strategy-lab.md
│   │   ├── risk-sentinel.md
│   │   └── signal-executor.md
│   ├── health-squad/
│   │   ├── _index.md
│   │   ├── protocol-manager.md
│   │   ├── research-analyst.md
│   │   ├── nutrition-coach.md
│   │   └── train-recovery.md
├── meetings/              ← Atas de reuniões e sincronizações
│   ├── drafts/
│   └── archive/
├── improvements/          ← Propostas de melhoria
│   ├── proposals/         ← Idéias novas (para revisão)
│   └── implemented/       ← O que foi aprovado e implementado
├── tasks/                 ← Gerenciamento de tarefas
│   ├── backlog.md
│   ├── in-progress.md
│   └── done.md
└── knowledge/             ← Base de conhecimento compartilhada
    └── shared-context.md
```

---

_Criado em 30 de maio de 2026. Vamos longe juntos._ 🐦✨

## 📦 Plugins

Plugins empacotam skills + hooks + referências para instalação como unidade.

| Plugin | Skills | Status |
|--------|--------|--------|
| bando-plugins | automation-recommender | ✅ Ativo |
| health-protocol | 🏥 (planejado) | 📝 Design |
| finance-plugin | 💰 (planejado) | 📝 Design |

📁 crew/plugins/ — Estrutura de plugins
📁 plugins/bando-plugins/skills/ — Skills registradas
📁 plugins/bando-plugins/references/ — Docs de referência
📁 plugins/bando-plugins/samples/ — Templates de exemplo

---

"Inspired by [Anthropic Claude Plugins](https://github.com/anthropics/claude-plugins-official) — adaptado pro ecossistema OpenClaw × MultiCA."


