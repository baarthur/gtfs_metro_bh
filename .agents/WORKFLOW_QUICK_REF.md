# Shared agent workflow / Fluxo compartilhado

Codex reads `AGENTS.md`. Claude Code reads `CLAUDE.md`, which imports the same instructions.
Both use the canonical procedures in `.agents/skills/`; Claude adapters live in `.claude/skills/`.

## Session / Sessão

1. Read `AGENTS.md` and inspect the worktree.
2. Read relevant entries in `MEMORY.md` and `BACKLOG.md`.
3. For substantial changes, write a plan in `quality_reports/plans/`.
4. Implement, rebuild feeds, run tests and record the verification scope.
5. Update durable decisions or the handoff log when needed.

## Skills / Skills disponíveis

| Name | English | Português |
| --- | --- | --- |
| `gtfs-audit` | Audit GTFS integrity | Auditar feeds GTFS |
| `spatial-qa` | Inspect spatial quality | Verificar shapes e plataformas |
| `service-scenarios` | Compare operating scenarios | Configurar cenários operacionais |
| `osm-match` | Evaluate OSM matching | Avaliar correspondência OSM |
| `routing-smoke` | Test R5 routing | Testar roteamento R5 |
| `review-r` | Review R code | Revisar código R |
| `diagnose` | Diagnose build failures | Diagnosticar falhas |
| `capture-environment` | Record the R environment | Registrar ambiente R |
| `checkpoint` | Write a handoff | Registrar continuidade |
| `commit` | Commit on explicit request | Criar commit mediante pedido explícito |
| `interview-me` | Clarify requirements | Esclarecer requisitos |

Ask in either language, for example “review-r em R/geometry.R” or “use checkpoint”. The canonical procedure is `.agents/skills/<name>/SKILL.md`. Commits and remote changes require explicit authorization.
