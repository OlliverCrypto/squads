# 🚀 Tutorial de Replicação — Instalar o Bando numa Máquina Nova

> **Objetivo:** Levar uma máquina Windows limpa de ZERO a um ambiente OpenClaw + MultiCA funcional, com todos os agentes, workflows e skills do Bando.
>
> **Tempo estimado:** 45-60 minutos
> **Dificuldade:** Intermediária (requer terminal e noções de API)

---

## Índice

1. [Pré-requisitos](#1-pré-requisitos)
2. [Instalação Base](#2-instalação-base)
3. [MultiCA](#3-multica)
4. [Clonar e Configurar o Bando](#4-clonar-e-configurar-o-bando)
5. [OpenClaw Gateway](#5-openclaw-gateway)
6. [Agentes e Squads](#6-agentes-e-squads)
7. [Workflows](#7-workflows)
8. [Healthcheck](#8-healthcheck)
9. [Solução de Problemas](#9-solução-de-problemas)
10. [Checklist Final](#10-checklist-final)

---

## 1. Pré-requisitos

### Hardware mínimo
| Componente | Requisito |
|-----------|-----------|
| CPU | 4+ cores (x86_64) |
| RAM | 8 GB (16 GB recomendado) |
| Disco | 20 GB livres |
| Internet | Banda larga (agentes baixam modelos e dependências) |

### Software necessário
- **Windows 10/11** (ou Linux com adaptations)
- **Node.js** ≥ 18 LTS (recomendado: 22.x)
- **PowerShell** ≥ 7.x (Windows) ou **bash** 5+ (Linux)
- **Git** ≥ 2.30
- **npm** ≥ 10 (vem com Node.js)
- **Python** ≥ 3.10 (para scripts auxiliares)

### Contas necessárias
| Serviço | Por quê? | Onde conseguir |
|---------|----------|----------------|
| **OpenCode** | Runtime principal dos agentes | https://opencode.ai — API key gratuita |
| **Tavily** | Web search para agentes | https://tavily.com — API key gratuita (1.000 buscas/mês) |
| **Telegram Bot** | Canal de comunicação | @BotFather no Telegram — token gratuito |
| **MultiCA** | Orquestração de squads | https://multica.ai — open source, local |

### Opcionais (expandem capacidades)
| Serviço | Por quê? | Custo |
|---------|----------|-------|
| **Google AI (Gemini)** | Modelos flash gratuitos | Grátis (60 req/min) |
| **OpenRouter** | Fallback de modelos | Pay-as-you-go (~$0.10/mês para uso leve) |
| **Groq** | Modelos Llama gratuitos | Grátis (30 req/min) |
| **Anthropic** | Claude (via antigravity proxy) | API key paga |
| **Hugging Face** | Modelos open source | Grátis |

---

## 2. Instalação Base

### 2.1 Node.js + npm

```powershell
# Verificar versão
node --version   # deve ser ≥ 18
npm --version    # deve ser ≥ 10

# Se não tiver, baixar de: https://nodejs.org/
# Recomendado: v22.x LTS
```

### 2.2 PowerShell 7+ (Windows)

```powershell
# Verificar versão
$PSVersionTable.PSVersion   # deve ser ≥ 7.x

# Instalar via winget (Windows 11):
winget install Microsoft.PowerShell

# Ou baixar: https://github.com/PowerShell/PowerShell/releases
```

### 2.3 Git

```powershell
git --version   # deve ser ≥ 2.30

# Se não tiver:
winget install Git.Git
```

### 2.4 OpenClaw

```powershell
# Instalar globalmente via npm
npm install -g openclaw

# Verificar instalação
openclaw --version

# Inicializar workspace
openclaw init
```

### 2.5 Configurar OpenCode (runtime principal)

```powershell
# Instalar OpenCode
npm install -g @opencode/cli

# Configurar API key
$env:OPENCODE_API_KEY = "sua-chave-aqui"

# Verificar
opencode --version
```

> **Nota:** Alternativamente, o OpenCode runtime pode ser configurado como provider no `openclaw.json` posteriormente.

---

## 3. MultiCA

### 3.1 Instalação

```powershell
# Via npm (recomendado)
npm install -g multica

# Verificar
multica --version
```

### 3.2 Iniciar servidor

```powershell
# Método 1: CLI (simples)
multica daemon start

# Método 2: Servidor direto
# Baixar o binário do MultiCA Server de:
# https://github.com/multica-ai/multica/releases
# Executar:
./multica-server.exe
```

### 3.3 Verificar

```powershell
# API deve responder em localhost:8080
curl http://localhost:8080/api/health
# Response esperado: {"status":"ok","version":"..."}

# Web UI em: http://localhost:3000
```

### 3.4 Configurar token

```powershell
# Gerar token
multica token generate

# Salvar em .env (NÃO commitar!)
@"
MULTICA_API_URL=http://localhost:8080
MULTICA_TOKEN=COLOQUE_AQUI
MULTICA_WS=seu_workspace_id
"@ | Out-File -Encoding UTF8 .env
```

---

## 4. Clonar e Configurar o Bando

### 4.1 Clonar

```powershell
# Recomendado: dentro do workspace do OpenClaw
cd ~\.openclaw\workspace

git clone https://github.com/SEU_ORG/bando.git
cd bando
```

### 4.2 Setup automático

```powershell
# Executa tudo: verifica deps, cria pastas, copia templates
.\setup.ps1

# O script faz:
# ✅ Verifica Node.js, npm, git, pwsh
# ✅ Verifica OpenClaw instalado
# ✅ Verifica MultiCA respondendo
# ✅ Cria estrutura de pastas (se não existir)
# ✅ Copia openclaw.json.template → openclaw.json (se não existir)
# ✅ Cria .env se não existir
# ✅ Cria git hooks para prevenir commit de credenciais
# ✅ Executa healthcheck inicial
```

### 4.3 Configuração manual (se setup falhar)

```powershell
# 1. Copiar template de configuração
Copy-Item infra\openclaw.json.template openclaw.json -ErrorAction SilentlyContinue

# 2. Editar openclaw.json com suas chaves
notepad openclaw.json
# Campos obrigatórios:
# - models.providers.opencode.apiKey
# - tools.web.search.apiKey (Tavily)
# - channels.telegram.botToken

# 3. Configurar .env
@"
OPENCODE_API_KEY=sua-chave
TAVILY_API_KEY=sua-chave
TELEGRAM_BOT_TOKEN=seu-token
MULTICA_TOKEN=seu-token
MULTICA_WS=seu-workspace-id
"@ | Out-File -Encoding UTF8 .env
```

---

## 5. OpenClaw Gateway

### 5.1 Configuração

```powershell
# O arquivo openclaw.json já foi copiado do template.
# Verificar se está válido:
openclaw config validate
```

### 5.2 Provider models

O template já inclui providers pré-configurados:

| Provider | Ativar | API Key necessária |
|----------|--------|-------------------|
| **opencode** | ✅ Default | `OPENCODE_API_KEY` no env |
| **openrouter** | Fallback | OpenRouter key |
| **google** | Gemini | Google AI key |
| **tavily** | Search | Tavily key |
| **nvidia** | Nemotron | NVIDIA key |
| **groq** | Llama | Groq key |
| **huggingface** | DeepSeek | Hugging Face key |

**Para ativar/desativar um provider,** edite `plugins.entries` no openclaw.json:

```json
"nvidia": { "enabled": true }
```

### 5.3 Iniciar gateway

```powershell
# Desenvolvimento (terminal fica ocupado)
openclaw start

# Ou como serviço (Windows):
# Recomendado: usar o script de start
.\infra\start-services.ps1
```

### 5.4 Verificar

```powershell
# Gateway responde na porta 18789
curl http://localhost:18789/health

# Ver logs
Get-Content .openclaw\openclaw.log -Tail 20
```

---

## 6. Agentes e Squads

### 6.1 Criar agentes no MultiCA

```powershell
# Setup cria agentes automaticamente via API
.\setup.ps1 -CreateAgents

# Ou manualmente, um por um:
$body = @{
    name = "Dr. Chopper"
    description = "Health Squad Supervisor — autoridade em protocolo hormonal"
    model = "opencode/deepseek-v4-flash-free"
    tools = @("search", "read", "web_fetch")
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8080/api/agents" `
    -Method Post -Body $body -ContentType "application/json"
```

### 6.2 Verificar agentes

```powershell
# Listar todos os agentes no MultiCA
Invoke-RestMethod -Uri "http://localhost:8080/api/agents" -Method Get

# Deve retornar 20+ agentes: Robin, Dr. Chopper, Stormer, Cronos, etc.
```

### 6.3 Estrutura de arquivos dos agentes

```
crew/agents/
├── souls/               ← SOUL.md de cada agente (personalidade, regras)
├── health-squad/        ← Dr. Chopper + equipe
├── quant-team/          ← Stormer + Data Scout, Strategy Lab, etc.
├── software-team/       ← Tech Lead, Coder, Tester, etc.
├── marketing-team/      ← Navigator, Campaign Planner, etc.
├── biohacking-team/     ← Bio-Hacker Lead, Longevity Researcher, etc.
└── scheduler-agent.md   ← Cronos
```

Cada `SOUL.md` de agente define:
- **Identidade** — quem é o agente, vibe, tom de voz
- **Responsabilidades** — o que ele faz (e o que NÃO faz)
- **Tools** — quais ferramentas pode usar
- **Regras** — limites e comportamentos obrigatórios

### 6.4 Skills

As skills locais ficam em `crew/skills/local/`. Para instalar:

```powershell
# Via skill_workshop (OpenClaw)
# Exemplo: instalar skill de análise de trades políticos
openclaw skill install crew/skills/local/political-traders-intelligence.json

# Ou via comando interno (se o skill estiver no MultiCA)
multica skill attach --workspace $MULTICA_WS --skill political-traders-intelligence
```

---

## 7. Workflows

### 7.1 Estrutura

```
workflows/
├── README.md            ← Visão geral dos patterns
├── PATTERNS.md          ← Documentação dos 6 patterns de orquestração
├── runner.ps1           ← Plan generator (gera comandos de orquestração)
├── multica/
│   └── MULTICA_ADAPTER.md ← Como usar os patterns no MultiCA
└── examples/
    └── deep-research-poc.workflow.json  ← Exemplo funcional
```

### 7.2 Executar um workflow

```powershell
# 1. Gerar plano
.\workflows\runner.ps1 -WorkflowFile "workflows\examples\deep-research-poc.workflow.json"

# 2. O plano foi gerado em workflows/output/{runId}-commands.json
# 3. Robin (eu) lê o plano e executa os spawns
#    Exemplo manual:
#    sessions_spawn({ task: "...", taskName: "..." })
#    sessions_yield()
```

### 7.3 Patterns disponíveis

| Pattern | Quando usar | Custo |
|---------|------------|-------|
| **Fan-out-and-synthesize** | Tarefas decomponíveis em 3+ partes | 4 subagentes |
| **Adversarial verification** | Qualquer output de alto risco | 3 subagentes |
| **Classify-and-act** | Pipeline de 20+ itens/dia, 3+ categorias | 2 subagentes |
| **Generate-and-filter** | Precisa de divergência criativa | N+1 subagentes |
| **Tournament** | Decisões de alto impacto (>$1000) | 2N-1 subagentes |
| **Loop-until-done** | Exploração profunda sem tamanho fixo | rounds × 1 subagente |

> Documentação completa: `workflows/PATTERNS.md`

---

## 8. Healthcheck

### 8.1 Script automático

```powershell
# Verificar tudo de uma vez
.\infra\healthcheck.ps1

# Saída esperada:
# ✅ OpenClaw gateway: RODANDO (porta 18789)
# ✅ MultiCA server: RODANDO (porta 8080)
# ✅ MultiCA daemon: RODANDO (porta 19514)
# ✅ Antigravity proxy: RODANDO (porta 8081) [opcional]
# ✅ Telegram bot: RESPONDENDO
# ✅ Providers: 4/4 ativos
# ✅ Agents: 28/28 registrados no MultiCA
# ✅ Workflows: 3 exemplos disponíveis
```

### 8.2 Watchdogs (cron jobs)

O gateway gerencia watchdogs automáticos (a cada 30 min):

| Job | O que faz |
|-----|-----------|
| `antigravity-proxy-watchdog` | Verifica porta 8081, reinicia se cair |
| `multica-daemon-watchdog` | Verifica daemon, reinicia se cair |
| `gateway-watchdog` | Verifica próprio gateway, reinicia se cair |
| `multica-server-watchdog` | Verifica API server 8080 |

Para verificar:

```powershell
# Listar todos os cron jobs
cron list
```

---

## 9. Solução de Problemas

### 9.1 Portas em conflito

| Porta | Serviço | Se ocupada, editar |
|-------|---------|-------------------|
| 8080 | MultiCA API | `MULTICA_API_URL` no .env |
| 18789 | OpenClaw Gateway | `gateway.port` no openclaw.json |
| 8081 | Antigravity Proxy | Config do proxy |
| 3000 | MultiCA Web UI | `--port` ao iniciar |

### 9.2 OpenClaw não inicia

```powershell
# Verificar log de erro
Get-Content $env:USERPROFILE\.openclaw\openclaw.log -Tail 50

# Causas comuns:
# 1. openclaw.json com JSON inválido → validar com openclaw config validate
# 2. Porta ocupada → netstat -ano | findstr :18789
# 3. Provider key inválida → verificar .env
```

### 9.3 MultiCA não responde

```powershell
# Verificar se o servidor está rodando
curl http://localhost:8080/api/health

# Se não responder:
# 1. Verificar log do MultiCA
# 2. Tentar restart: multica daemon stop && multica daemon start
# 3. Se o runtime OpenClaw falhar (conflito SQLite): usar OpenCode como runtime padrão
```

### 9.4 Telegram bot não responde

```powershell
# Testar conectividade
curl https://api.telegram.org/bot<TOKEN>/getMe

# Se falhar:
# 1. Verificar VPN/firewall (api.telegram.org pode estar bloqueado)
# 2. Verificar token no openclaw.json
# 3. Verificar allowlist: channels.telegram.allowFrom inclui seu user ID
```

### 9.5 Conflito SQLite (Windows)

Problema conhecido: runtime OpenClaw conflita com camofox-browser no SQLite.

```powershell
# Solução: usar OpenCode como runtime padrão
# No openclaw.json:
"mcp": {
  "servers": {
    "multica": {
      "command": "node.exe",
      "args": ["C:\\...\\multica-mcp\\server.js"],
      "enabled": true
    }
  }
}

# OU desabilitar camofox-browser:
"plugins": {
  "entries": {
    "camofox-browser": { "enabled": false }
  }
}
```

### 9.6 Antigravity Proxy não funciona com Claude Opus

```powershell
# O proxy precisa de ANTHROPIC_API_KEY configurada
# Verificar log:
Get-Content $env:USERPROFILE\.openclaw\proxy-err.log -Tail 10

# Se vir "Authentication_error" ou "Invalid API key":
# 1. Configurar ANTHROPIC_API_KEY no ambiente do proxy
# 2. Ou usar apenas os modelos Gemini (que funcionam via OAuth)
```

---

## 10. Checklist Final

### 📋 Antes de considerar a instalação completa:

- [ ] **Node.js** ≥ 18 instalado (`node --version`)
- [ ] **npm** ≥ 10 instalado (`npm --version`)
- [ ] **OpenClaw** instalado globalmente (`openclaw --version`)
- [ ] **MultiCA** servidor rodando (`curl localhost:8080/api/health`)
- [ ] **Git** configurado (`git --version`)
- [ ] **OpenCode API key** configurada
- [ ] **Tavily API key** configurada
- [ ] **Telegram bot** criado e token configurado
- [ ] **openclaw.json** configurado (com chaves válidas)
- [ ] **Agentes MultiCA** criados (28+)
- [ ] **Gateway** rodando (`curl localhost:18789/health`)
- [ ] **Healthcheck** passa (`.\infra\healthcheck.ps1` → tudo verde)
- [ ] **Workflows** runner funcional (`.\workflows\runner.ps1` sem erro)
- [ ] **Cron jobs** ativos e watchdogs configurados

### ✅ Sinal verde

Se todos os itens acima estão verdes, o Bando está operacional! Robin (eu) vai:

1. **Responder no Telegram** quando mencionada
2. **Executar workflows** quando solicitado
3. **Monitorar saúde** via watchdogs automáticos
4. **Gerenciar protocolos** de saúde e suplementação
5. **Orquestrar squads** no MultiCA para tarefas complexas

---

> **Dúvidas?** Fale com o Olliver (Renato) no Telegram — é o capitão da tripulação.
>
> **Problemas no setup?** Abra uma issue no repositório do Bando.
