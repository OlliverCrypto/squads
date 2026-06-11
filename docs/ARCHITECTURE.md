# 🏗️ Arquitetura de Squads > Agents > Skills > Scripts

> **Consulta técnica:** Robin (DeepSeek V4) com base nos patterns consolidados na sessão de 10-11/Jun/2026.
> **Revisão pendente:** Claude Opus 4.6 via antigravity — aguardando reset de rate limits (~09h-19h GMT-3)
>
> **Data:** 2026-06-11 00:38 GMT-3

---

## 1. Filosofia da Estrutura

```
Cada Squad gerencia Agent(s) que executam Skill(s) materializadas em Script(s).
```

- **Squad** = unidade organizacional com objetivo de negócio (ex: Health, Quant, Software)
- **Agent** = membro do squad com personalidade e tools definidas
- **Skill** = procedimento reutilizável que o agent pode executar
- **Script** = implementação concreta da skill (Python, PowerShell, JS)

### Árvore de decisão

```
Um SQUAD existe quando:
├── Múltiplos agentes colaboram para um objetivo comum
├── Há necessidade de orquestração entre agentes
└── O resultado é maior que a soma das partes

Um AGENT existe quando:
├── Tem personalidade/identidade própria (SOUL.md)
├── Tem tools específicas e limite de escopo
└── Pode operar de forma semi-autônoma

Uma SKILL existe quando:
├── Um procedimento repetitivo foi validado ≥3 vezes
├── Pode ser documentado como steps reproduzíveis
└── Precisa de script(s) para automação

Um SCRIPT existe quando:
├── A skill requer automação (não é só procedimento mental)
├── Precisa ser executado headless (cron, trigger, workflow)
└── Pode ser versionado e testado
```

---

## 2. Estrutura de Diretórios

```
bando/
├── crew/                              ← RAÍZ DA TRIPULAÇÃO
│   ├── _index.md                      ← Mapa de todos os squads e agentes
│   │
│   ├── agents/                        ← DEFINIÇÕES DOS AGENTES
│   │   ├── souls/                     ← SOUL.md de cada agente (personalidade)
│   │   │   ├── chopper-health-soul.md
│   │   │   ├── stormer-finance-soul.md
│   │   │   ├── cronos-scheduler-soul.md
│   │   │   └── meta-agent-soul.md
│   │   │
│   │   ├── health-squad/             ← SQUAD: Saúde
│   │   │   ├── _index.md             ← Squad manifesto (objetivo, integrantes, regras)
│   │   │   ├── dr-chopper.md         ← Supervisor
│   │   │   ├── protocol-manager.md
│   │   │   ├── research-analyst.md
│   │   │   ├── nutrition-coach.md
│   │   │   └── train-and-recovery.md
│   │   │
│   │   ├── quant-team/               ← SQUAD: Quant/Market
│   │   │   ├── _index.md
│   │   │   ├── stormer.md            ← Líder
│   │   │   ├── data-scout.md
│   │   │   ├── knowledge-vault.md
│   │   │   ├── strategy-lab.md
│   │   │   ├── risk-sentinel.md
│   │   │   └── signal-executor.md
│   │   │
│   │   ├── software-team/            ← SQUAD: Software
│   │   │   ├── _index.md
│   │   │   ├── tech-lead.md
│   │   │   ├── planner.md
│   │   │   ├── coder.md
│   │   │   ├── tester.md
│   │   │   ├── researcher.md
│   │   │   ├── solution-scout.md
│   │   │   ├── code-reviewer.md
│   │   │   └── refinement-engineer.md
│   │   │
│   │   ├── marketing-team/           ← SQUAD: Marketing
│   │   │   ├── _index.md
│   │   │   ├── navigator.md
│   │   │   ├── market-researcher.md
│   │   │   ├── campaign-planner.md
│   │   │   ├── creative-refinement.md
│   │   │   └── content-reviewer.md
│   │   │
│   │   └── biohacking-team/          ← SQUAD: Biohacking
│   │       ├── _index.md
│   │       ├── biohacker-lead.md
│   │       ├── longevity-researcher.md
│   │       ├── neuro-architect.md
│   │       ├── metabolic-engineer.md
│   │       ├── epigenetics-analyst.md
│   │       └── stack-integrator.md
│   │
│   ├── skills/                       ← SKILLS (procedimentos reutilizáveis)
│   │   ├── _index.md                 ← Catálogo de skills por squad
│   │   ├── local/                    ← Skills locais registradas via skill_workshop
│   │   │   ├── political-traders-intelligence.json
│   │   │   ├── research-knowledge-super-skill.json
│   │   │   └── squad-distillations.json
│   │   │
│   │   └── squad-skills/             ← Skills organizadas por squad
│   │       ├── health/               ← Skills do Health Squad
│   │       │   ├── protocol-review/
│   │       │   │   ├── SKILL.md      ← Procedimento de revisão de protocolo
│   │       │   │   └── scripts/      ← Scripts que automatizam partes da skill
│   │       │   │       ├── check-interactions.ps1
│   │       │   │       └── validate-dose.py
│   │       │   ├── supplement-audit/
│   │       │   │   ├── SKILL.md
│   │       │   │   └── scripts/
│   │       │   │       └── audit-supplements.py
│   │       │   └── exam-analysis/
│   │       │       ├── SKILL.md
│   │       │       └── scripts/
│   │       │           ├── parse-lab-results.py
│   │       │           └── generate-report.ps1
│   │       │
│   │       ├── quant/                ← Skills do Quant Team
│   │       │   ├── market-scan/
│   │       │   │   ├── SKILL.md
│   │       │   │   └── scripts/
│   │       │   │       ├── scan-markets.py
│   │       │   │       └── alert-opportunities.ps1
│   │       │   ├── portfolio-analysis/
│   │       │   │   ├── SKILL.md
│   │       │   │   └── scripts/
│   │       │   │       └── analyze-portfolio.py
│   │       │   └── political-trades/
│   │       │       ├── SKILL.md
│   │       │       └── scripts/
│   │       │           ├── capitol_trades_scraper.py
│   │       │           ├── house_clerk_scraper.py
│   │       │           ├── scoring_engine.py
│   │       │           ├── validation_crossref.py
│   │       │           ├── openinsider_integrator.py
│   │       │           └── telegram_alerts.py
│   │       │
│   │       ├── software/             ← Skills da Software Team
│   │       │   ├── code-review/
│   │       │   │   ├── SKILL.md
│   │       │   │   └── scripts/
│   │       │   │       └── review-guide.ps1
│   │       │   └── architecture/
│   │       │       ├── SKILL.md
│   │       │       └── scripts/
│   │       │
│   │       ├── marketing/            ← Skills da Marketing Team
│   │       │   └── campaign-plan/
│   │       │       ├── SKILL.md
│   │       │       └── scripts/
│   │       │
│   │       └── biohacking/           ← Skills do Biohacking Squad
│   │           ├── stack-optimization/
│   │           │   ├── SKILL.md
│   │           │   └── scripts/
│   │           └── sleep-analysis/
│   │               ├── SKILL.md
│   │               └── scripts/
│   │
│   ├── scripts/                      ← SCRIPTS COMPARTILHADOS (cross-squad)
│   │   ├── _index.md
│   │   ├── lib/                      ← Bibliotecas compartilhadas entre scripts
│   │   │   ├── multica-api.ps1       ← Wrapper para API do MultiCA
│   │   │   ├── openclaw-helper.ps1   ← Wrapper para comandos OpenClaw
│   │   │   └── telegram-sender.ps1   ← Envio de mensagens Telegram
│   │   └── tools/                    ← Ferramentas utilitárias
│   │       ├── healthcheck.ps1
│   │       ├── setup.ps1
│   │       └── sanitize-creds.ps1
│   │
│   ├── findings/                     ← DESCOBERTAS TÉCNICAS (cross-squad)
│   │   ├── estradiol-libido-erecao-2026-06-04.md
│   │   ├── exames-sangue-2026-06-01.md
│   │   ├── modelos-free-06-2026.md
│   │   ├── multica-roteiro-acesso.md
│   │   └── ...
│   │
│   ├── knowledge/                    ← CONHECIMENTO COMPARTILHADO
│   │   ├── shared-context.md         ← Contexto que TODO agente deve saber
│   │   ├── founders-playbook-robin.md
│   │   ├── founders-playbook-stormer.md
│   │   ├── tabela-exames-completa.md
│   │   └── checklist-exames-olliver.md
│   │
│   └── tasks/                        ← TAREFAS (log de trabalho)
│       ├── backlog.md
│       ├── in-progress.md
│       └── done.md
│
└── workflows/                        ← WORKFLOWS (orquestração multi-agente)
    ├── README.md
    ├── PATTERNS.md
    ├── runner.ps1
    ├── multica/
    │   └── MULTICA_ADAPTER.md
    └── examples/
        └── deep-research-poc.workflow.json
```

---

## 3. Formato dos Arquivos (Templates)

### Squad: `squad-name/_index.md`

```markdown
# 🏥 Squad: Health Squad

> **Supervisor:** Dr. Chopper
> **Agentes:** 5 (Dr. Chopper, Protocol Manager, Research Analyst, Nutrition Coach, Train & Recovery)
> **Objetivo:** Gerenciar protocolos de saúde, suplementação e performance do Capitão.
> **Workflow de ativação:** `workflows/health/deep-dive.workflow.json`

## Integrantes

| Papel | Agente | SOUL | Tools |
|-------|--------|------|-------|
| Supervisor | Dr. Chopper | `agents/souls/chopper-health-soul.md` | search, read, web_fetch |
| Protocol Manager | Protocol Manager | — | read, write |
| Research Analyst | Research Analyst | — | search, read |
| Nutrition Coach | Nutrition Coach | — | search, read, write |
| Train & Recovery | Train & Recovery | — | search, read |

## Skills do Squad

| Skill | Descrição | Agente executor | Scripts |
|-------|-----------|-----------------|---------|
| `protocol-review` | Revisão de protocolo hormonal | Dr. Chopper | `skills/squad-skills/health/protocol-review/scripts/` |
| `supplement-audit` | Auditoria de suplementos | Nutrition Coach | `skills/squad-skills/health/supplement-audit/scripts/` |
| `exam-analysis` | Análise de exames laboratoriais | Research Analyst | `skills/squad-skills/health/exam-analysis/scripts/` |

## Workflows

| Workflow | Pattern | Quando usar |
|----------|---------|-------------|
| Deep Dive Hormonal | fan-out + adversarial | A cada exame de sangue |
| Auditoria Semanal | generate-and-filter | Segunda-feira |
| Revisão de Protocolo | adversarial | Antes de qualquer mudança de dose |

## Regras do Squad

1. **Dr. Chopper é a autoridade máxima** em protocolo hormonal (ordem do Capitão)
2. **Verificação dupla** em qualquer recomendação de dose
3. **Saúde > pressa** — revisar antes de responder
4. Nível de autonomia: `medium` (gates humanos para mudanças de protocolo)
```

### Agent: `squad-name/agent-name.md`

```markdown
# 🧪 Dr. Chopper — Health Squad Supervisor

> **Squad:** Health Squad | **Papel:** Supervisor
> **Modelo:** opencode/deepseek-v4-flash-free
> **Tools:** search, read, web_fetch, write (restrito a crew/findings/)
>
> **SOUL.md:** `crew/agents/souls/chopper-health-soul.md`

## Responsabilidades

1. Autoridade máxima em protocolo hormonal do Capitão
2. Revisar e aprovar qualquer mudança de dose
3. Coordenar Research Analyst e Protocol Manager
4. Reportar ao Capitão via Robin

## Skills que executa

| Skill | Nível | Última execução |
|-------|-------|-----------------|
| protocol-review | ✅ Proficiente | 10/Jun/2026 |
| supplement-audit | ⚠️ Requer supervisão | 08/Jun/2026 |
| exam-analysis | ✅ Proficiente | 01/Jun/2026 |

## Limites

- ❌ Não altera dose sem validação
- ❌ Não define schedule por conta própria
- ✅ Pode pesquisar e recomendar, mas decisão final é do Capitão

## Chat MultiCA

- Agent ID: `c6db5a7a`
- Squad ID: `5d7da249`
```

### Skill: `squad-skills/<squad>/<skill>/SKILL.md`

```markdown
# 🎯 Skill: Protocol Review

> **Squad:** Health Squad
> **Agente executor:** Dr. Chopper
> **Tipo:** Pesquisa + Análise + Recomendação
> **Scripts associados:** `scripts/check-interactions.ps1`, `scripts/validate-dose.py`

## Propósito

Revisar e validar alterações no protocolo hormonal do Capitão antes de implementar.

## Gatilhos

- [ ] Resultado de exame de sangue recebido
- [ ] Proposta de alteração de dose (de qualquer fonte)
- [ ] Solicitação direta do Capitão
- [ ] Pesquisa semanal do Health Squad (LIF-8)

## Steps

### Step 1: Coletar dados atuais
- Buscar último resultado de exame (crew/findings/mais-recente)
- Verificar protocolo atual em MEMORY.md
- Consultar log de administrações (crew/logs/historico-administracoes.md)

### Step 2: Pesquisar evidências
- Para cada substância no protocolo, buscar:
  - PubMed ou guidelines para dose e frequência
  - Interações medicamentosas conhecidas
  - Efeitos colaterais documentados
- Usar tools: `search`, `web_fetch`

### Step 3: Análise de impacto
- Calcular T:E2 ratio esperado
- Verificar risks: cardiovascular, lipídico, hepático
- Cruzar com perfil do Capitão (idade, histórico, comorbidades)

### Step 4: Recomendação
- Formatar como: "Manter/Ajustar/Remover [substância] de [dose_antiga] para [dose_nova]"
- Incluir justificativa com referências
- Nível de confiança: alto/médio/baixo

### Step 5: Revisão adversarial
- Submeter a outro agente do squad para desafiar
- Incorporar feedback ou justificar por que foi rejeitado

### Step 6: Report
- Salvar em `crew/findings/` com data
- Notificar Capitão via Robin

## Exemplos de Uso

```powershell
# Exemplo: Revisão de Enantato 75mg→50mg (LIF-7)
# 1. Dr. Chopper recebe resultado: T=973, E2=94, ratio=10.35
# 2. Pesquisa: T:E2 ratio ideal para T~1000 é 15-22:1
# 3. Conclusão: Reduzir Enantato 75mg→50mg ds2dn
# 4. Protocol Manager valida cadência
# 5. Research Analyst busca evidências de sustentabilidade da dose
# 6. Report salvo em crew/findings/lif7-executed.md
# 7. Lembrete atualizado no Cronos
```

## Critérios de Sucesso

- [ ] Recomendação baseada em ≥2 fontes independentes
- [ ] Revisor adversarial aprovou ou teve feedback incorporado
- [ ] Capitão foi notificado e respondeu
- [ ] Cronos atualizou lembretes (se aplicável)
- [ ] Alteração documentada em crew/logs/
```

### Script: `squad-skills/<squad>/<skill>/scripts/<name>.ps1`

```powershell
<#
.SYNOPSIS
    Valida interações entre substâncias do protocolo atual.
.DESCRIPTION
    Lê o protocolo atual de MEMORY.md ou arquivo informado,
    cruza com base de interações conhecidas, e reporta alertas.
.PARAMETER ProtocolFile
    Path para arquivo JSON do protocolo atual.
.PARAMETER OutputFile
    Path para salvar o relatório de interações.
#>

param(
    [string]$ProtocolFile = "",
    [string]$OutputFile = "crew/findings/interaction-report.json"
)

# --- Código da skill ---
# Cada script DEVE:
# 1. Ser executável de forma autônoma (CLI)
# 2. Aceitar parâmetros para flexibilidade
# 3. Reportar erros de forma estruturada
# 4. Salvar output em arquivo (não só console)
# 5. Ter help comment-based (para Get-Help funcionar)

Write-Host "🧪 Checking interactions..." -ForegroundColor Cyan
# ... lógica de validação ...
Write-Host "✅ Report saved to $OutputFile" -ForegroundColor Green
```

---

## 4. Contrato Skill → Workflow

```
┌─────────────────────────────────────────────────────┐
│                    WORKFLOW                         │
│  Orquestra múltiplos agentes executando skills      │
├─────────────────────────────────────────────────────┤
│                                                     │
│  ┌──────────┐   ┌──────────┐   ┌──────────┐        │
│  │ Agent A  │   │ Agent B  │   │ Agent C  │        │
│  │ Skill X  │   │ Skill Y  │   │ Skill Z  │        │
│  │ Scripts  │   │ Scripts  │   │ Scripts  │        │
│  └──────────┘   └──────────┘   └──────────┘        │
│                                                     │
└─────────────────────────────────────────────────────┘
```

### Como Robin invoca:

1. **Workflow** lê `workflows/examples/template.workflow.json`
2. Para cada fase, identifica qual **Agent** e qual **Skill**
3. Se a skill tem **script**, executa o script (headless)
4. Se a skill é procedural, spawna o agent com instruções
5. Coleta resultados, aplica pattern (adversarial, synthesize, etc.)
6. Gera output consolidado

---

## 5. Versionamento (Git)

```
bando/
├── crew/
│   ├── agents/          ← VERSIONADO (identidade dos agentes)
│   ├── skills/          ← VERSIONADO (procedimentos + scripts)
│   │   ├── SKILL.md     ← Sempre versionado
│   │   └── scripts/     ← Sempre versionado
│   ├── findings/        ← VERSIONADO (conhecimento consolidado)
│   └── knowledge/       ← VERSIONADO (contexto compartilhado)
│
├── workflows/           ← VERSIONADO (padrões de orquestração)
│
├── infra/               ← VERSIONADO (scripts de setup/healthcheck)
│
├── memory/              ← .gitignore (dados pessoais, diários)
├── crew/data/           ← .gitignore (dados de execução, trades)
├── crew/tasks/          ← .gitignore (log de trabalho interno)
├── crew/improvements/   ← .gitignore (propostas internas)
├── crew/quant-knowledge/← .gitignore (dados financeiros sensíveis)
└── workflows/output/    ← .gitignore (outputs de execução)
```

---

## 6. Pipeline de Criação de Nova Skill

```
[Descoberta] → [Protótipo] → [Skill] → [Script] → [Review] → [Merge]
```

| Fase | Ação | Artefato |
|------|------|----------|
| 1. Descoberta | Padrão identificado ≥3 vezes | Issue/nota em `tasks/backlog.md` |
| 2. Protótipo | Execução manual documentada | `crew/findings/prototype-YYYY-MM-DD.md` |
| 3. Skill | SKILL.md escrito com steps | `crew/skills/squad-skills/<squad>/<skill>/SKILL.md` |
| 4. Script | Automação implementada | `crew/skills/squad-skills/<squad>/<skill>/scripts/*` |
| 5. Review | Revisão adversarial do par | PR/revisão |
| 6. Merge | Integrado ao `main` | Git commit |

---

## 7. Pendências para Revisão do Opus

Quando as contas do antigravity resetarem (~09h GMT-3), o Claude Opus deve revisar:

1. **Esta arquitetura** — A estrutura squad > agent > skill > script está otimizada?
2. **O contrato Skill → Workflow** — A forma como skills são invocadas por workflows está correta?
3. **O formato SKILL.md** — Está completo para ser interpretado por LLM?
4. **A separação scripts vs skills** — Scripts devem ficar DENTRO da skill ou num diretório separado?
5. **Cross-squad scripts** — Scripts compartilhados (`crew/scripts/lib/`) estão bem isolados?
6. **Gitignore** — O que mais deve ser excluído do versionamento?
7. **Pipeline de criação** — A sequência descoberta→prototype→skill→script→review→merge está correta?

> 📌 Para executar a revisão: `sessions_spawn` com `model: "antigravity-proxy/claude-opus-4-6-thinking"` e task apontando para este arquivo.
