🔔 **Revisão do Claude Opus Pendente**

Quando os rate limits do antigravity resetarem (modelos devem ficar disponíveis ~09h-19h GMT-3), executar revisão adversária com Opus 4.6 Thinking.

**O que revisar** (em ordem de prioridade):

1. `docs/ARCHITECTURE.md` — Estrutura squad > agent > skill > script está otimizada?
2. `crew/models/registry.json` — 14 task profiles, routing, fallbacks estão corretos?
3. `crew/models/GUARDIAN.md` — Estratégia de guardian + cron + matriz de decisão?
4. `crew/models/scripts/model-guardian.ps1` — Script de health check está bem estruturado?
5. `crew/skills/_index.md` — Catálogo de skills por squad + pipeline de criação?
6. `crew/_index.md` — Mapa de 28 agentes em 5 squads?

**Pipeline de revisão:**
```
sessions_spawn({
  model: "antigravity-proxy/claude-opus-4-6-thinking",
  taskName: "opus-architecture-review",
  task: "VOCÊ É UM REVISOR ADVERSARIAL...
         Documentos a revisar:
         - bando/docs/ARCHITECTURE.md
         - bando/crew/models/registry.json
         - bando/crew/models/GUARDIAN.md
         - bando/crew/skills/_index.md
         
         Encontre gaps, erros conceituais, riscos de segurança,
         e recomendações específicas.
         
         Escreva revisão em: bando/docs/opus-review-YYYY-MM-DD.md"
})
```
