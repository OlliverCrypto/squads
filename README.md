# 🏴‍☠️ Bando — OpenClaw + MultiCA Ecosystem

> **Repositório oficial da tripulação de agentes orquestrados por Robin.**
> Organização do conhecimento, workflows, skills, e tutoriais de replicação.

## 📦 O que tem aqui

```
bando/
├── workflows/           ← Padrões de orquestração adaptados do Dynamic Workflow
├── crew/                ← Agentes, squads, skills, findings, scripts
├── tutorials/           ← Tutoriais de replicação para nova máquina
├── examples/            ← Workflows de exemplo prontos para uso
├── infra/               ← Scripts de setup, healthcheck, watchdog
└── docs/                ← Patrones, arquitetura, decisões
```

## 🚀 Quick Start (nova máquina)

```powershell
# 1. Clonar
git clone https://github.com/<ORG>/bando.git
cd bando

# 2. Executar setup interativo
.\setup.ps1

# 3. Verificar status
.\healthcheck.ps1
```

> Tutorial completo: `tutorials/REPLICATION.md`

## 🧠 Pré-requisitos

- **OpenClaw** ≥ 2026.6.1
- **MultiCA** (localhost:8080)
- **Node.js** ≥ 18
- **PowerShell** ≥ 7 (Windows) ou **bash** (Linux)
- **Git**

## 🔒 Segurança

⚠️ **NUNCA commitar:**
- `.env` — tokens, API keys
- `openclaw.json` — contém chaves (usar `openclaw.json.template` em vez disso)
- `*.log` — logs do proxy/gateway
- `data/` — dados de sessão
- `node_modules/` — dependências

> Template de configuração: `infra/openclaw.json.template`
