# 📊 QuantMind Team — Time de Finanças Quantitativas

> _"Transformamos dados brutos em inteligência estratégica."_

**Supervisor:** 💰 Stormer (Finance Agent)
**Inspiração:** [QuantMind](https://github.com/LLMQuant/quant-mind) — Knowledge extraction & retrieval framework para finanças quantitativas (NeurIPS 2025) do Dr. Roger 🧪
**Stack:** OpenClaw + MultiCA | Modelos gratuitos | Zero budget
**Criado em:** 05/06/2026

## Estrutura do Time

```
💰 Stormer (Supervisor | QuantMind Team)
│
├── 📡 QuantMind - Data Scout      — Coleta e ingestão de dados
├── 🗃️ QuantMind - Knowledge Vault  — Base de conhecimento + embeddings
├── 📈 QuantMind - Strategy Lab     — Fatores, backtesting, alpha
├── 🛡️ QuantMind - Risk Sentinel    — Risco, correlação, thesis breakers
└── ⚡ QuantMind - Signal Executor  — Sinais, sizing, rebalanceamento
```

## Arquitetura QuantMind

```
[Fontes de Dados]                    → 📡 Data Scout
  ├── arXiv / papers acadêmicos
  ├── News feeds (The Block, CoinDesk)
  ├── SEC filings / relatórios
  ├── APIs on-chain (DeFiLlama, Dune, Glassnode)
  ├── Dados de mercado (CoinGecko, TradingView)
  └── Twitter / fontes de sentimento
          │
          ▼
    📡 Data Scout                    → Extração + Parsing + Tagging
          │
          ▼
    🗃️ Knowledge Vault               → Estruturação + Embeddings + Indexação
          │
          ▼
    📈 Strategy Lab                  → Análise + Modelagem + Backtesting
    🛡️ Risk Sentinel                 → Risco + Correlação + VaR
          │
          ▼
    ⚡ Signal Executor               → Recomendações + Alertas + Ações
          │
          ▼
    💰 Stormer →    → Reporta pra Robin → Decision
```

## Modelos Atribuídos

| Agente | Modelo Principal | Custo |
|--------|-----------------|-------|
| 📡 QuantMind - Data Scout | `opencode/qwen3.6-plus-free` 🆓 | Grátis |
| 🗃️ QuantMind - Knowledge Vault | `opencode/deepseek-v4-flash-free` 🆓 | Grátis |
| 📈 QuantMind - Strategy Lab | `opencode/deepseek-v4-flash-free` 🆓 | Grátis |
| 🛡️ QuantMind - Risk Sentinel | `antigravity-proxy/gemini-3-flash` 🆓 | Grátis |
| ⚡ QuantMind - Signal Executor | `opencode/deepseek-v4-flash-free` 🆓 | Grátis |

## Regras do QuantMind Team

1. **Stormer é o gatekeeper** — todo insight do time passa por ele antes de chegar ao capitão
2. **Dados first** — toda recomendação precisa ser rastreável a fontes primárias
3. **Cenários sempre** — bull, base e bear case em toda análise
4. **Thesis breakers** — todo ativo monitorado precisa ter gatilhos de saída definidos
5. **Custo zero** — modelos gratuitos são a regra; exceções passam por Robin

## MultiCA Status 🟢

### Squad Criado 🎯

O **QuantMind Team** agora é um **Squad** oficial no MultiCA:

```
💰 Stormer (Líder/Supervisor)
├── 📡 QuantMind - Data Scout
├── 🗃️ QuantMind - Knowledge Vault
├── 📈 QuantMind - Strategy Lab
├── 🛡️ QuantMind - Risk Sentinel
└── ⚡ QuantMind - Signal Executor
```

**Squad ID:** `6ae080f8-257a-4f27-bc7d-ceeef7fa5704`

### Agentes (individuais)

| # | Agente | ID |
|---|--------|----|
| 📡 | QuantMind - Data Scout | `366fd0ef` |
| 🗃️ | QuantMind - Knowledge Vault | `ce4d7049` |
| 📈 | QuantMind - Strategy Lab | `0033bcf4` |
| 🛡️ | QuantMind - Risk Sentinel | `8c0ecce8` |
| ⚡ | QuantMind - Signal Executor | `99dd411e` |

**Pipeline issues criadas:**
- **LIF-3** — QuantMind Data Scout: Coletar dados iniciais (backlog)
- **LIF-4** — QuantMind Team: Supervisionar pipeline (Stormer, backlog)

**Stormer atualizado** com supervisão do QuantMind Team.

## Próximos Passos

- [ ] Integrar pipeline de ingestão de dados on-chain
- [ ] Criar knowledge base inicial (portfólio atual + top holdings)
- [ ] Configurar alertas de risco automáticos
- [ ] Primeira rodada de screening de fatores
- [ ] Setup de backtesting dos cenários do portfólio

---

_Construído com base na arquitetura QuantMind (Wang et al., NeurIPS 2025). Adaptado pro ecossistema OpenClaw × MultiCA._ 🐦📊
