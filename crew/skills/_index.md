# 🎯 Catálogo de Skills do Bando

> Skills organizadas por squad. Cada skill tem SKILL.md + scripts opcionais.
> Total: 3 skills locais registradas + 8 skills de squad em desenvolvimento.

## Skills Registradas (skill_workshop)

| Skill | Squad | Status | Última atualização |
|-------|-------|--------|-------------------|
| `political-traders-intelligence` | Quant | ✅ Registrada | 07/Jun/2026 |
| `research-knowledge-super-skill` | Cross-squad | ✅ Registrada | 08/Jun/2026 |
| `squad-distillations` | Cross-squad | ✅ Registrada | 07/Jun/2026 |

## Skills em Desenvolvimento

### 🏥 Health Squad

| Skill | Descrição | Agente líder | Scripts | Prioridade |
|-------|-----------|-------------|---------|------------|
| `protocol-review` | Revisão de protocolo hormonal | Dr. Chopper | `check-interactions.ps1`, `validate-dose.py` | 🔴 Alta |
| `supplement-audit` | Auditoria de suplementação | Nutrition Coach | `audit-supplements.py` | 🟡 Média |
| `exam-analysis` | Análise de exames | Research Analyst | `parse-lab-results.py`, `generate-report.ps1` | 🔴 Alta |

### 📊 Quant Team

| Skill | Descrição | Agente líder | Scripts | Prioridade |
|-------|-----------|-------------|---------|------------|
| `market-scan` | Varredura de mercados | Data Scout | `scan-markets.py`, `alert-opportunities.ps1` | 🟡 Média |
| `portfolio-analysis` | Análise de portfólio | Stormer | `analyze-portfolio.py` | 🟡 Média |
| `political-trades` | Análise de trades políticos | Data Scout | `capitol_trades_scraper.py`, `house_clerk_scraper.py`, `scoring_engine.py`, `validation_crossref.py`, `openinsider_integrator.py`, `telegram_alerts.py` | 🟢 Executando |

### 👨‍💻 Software Team

| Skill | Descrição | Agente líder | Scripts | Prioridade |
|-------|-----------|-------------|---------|------------|
| `code-review` | Revisão de código estruturada | Code Reviewer | `review-guide.ps1` | 🟡 Média |
| `architecture` | Propostas de arquitetura | Tech Lead | — | 🟢 Baixa |

### 🧭 Marketing Team

| Skill | Descrição | Agente líder | Scripts | Prioridade |
|-------|-----------|-------------|---------|------------|
| `campaign-plan` | Planejamento de campanhas | Campaign Planner | — | 🟢 Baixa |

### 🧬 Biohacking Squad

| Skill | Descrição | Agente líder | Scripts | Prioridade |
|-------|-----------|-------------|---------|------------|
| `stack-optimization` | Otimização do stack de biohacking | Stack Integrator | — | 🟡 Média |
| `sleep-analysis` | Análise de qualidade do sono | Neuro Architect | — | 🟢 Baixa |

---

## Como criar uma nova skill

```markdown
1. Identificar padrão que se repetiu ≥3 vezes
2. Criar diretório: crew/skills/squad-skills/<squad>/<skill-name>/
3. Escrever SKILL.md (usar template da ARCHITECTURE.md)
4. Implementar scripts em scripts/
5. Revisão adversarial por outro agente do squad
6. Registrar via skill_workshop (se for cross-squad)
7. Commit no git
```

## Como registrar via skill_workshop

```powershell
# Para skills que devem ser acessíveis globalmente (não só de um squad)
skill_workshop create \
  --name "<skill-name>" \
  --description "<descrição concisa, < 160 chars>" \
  --proposal_content "$(Get-Content crew/skills/squad-skills/<squad>/<skill>/SKILL.md -Raw)"
```
