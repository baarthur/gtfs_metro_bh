# GTFS Metrô BH

## Project / Projeto

Generate reproducible, non-official GTFS scenarios for Belo Horizonte lines 1 and 2.
Os cenários e as hipóteses operacionais estão em `R/service_spec.R`. Os mapas de origem ficam em
`data-raw/`. Preserve the source files and document changes to assumptions.

## Workflow / Fluxo

1. Inspect the worktree and preserve existing changes. Leia `MEMORY.md` e `BACKLOG.md` quando relevantes.
2. For substantial work, write a plan in `quality_reports/plans/`.
3. Implement reusable functions in `R/`. Keep orchestration in `R/build_gtfs.R`.
4. Run `Rscript R/build_gtfs.R` and `python3 tests/check_feed.py`.
5. Review segment diagnostics and GTFS validation. Record what was actually tested.
6. Update durable decisions in `MEMORY.md` and unfinished work in `BACKLOG.md`.

Read the shared rules in `.agents/rules/` as relevant. Codex and Claude Code share the
procedures in `.agents/skills/`. Claude adapters live in `.claude/skills/`.
Use the user's language. Responda em português quando o usuário escrever em português.

## Conventions / Convenções

- Use relative paths, explicit CRS and units, and `TRUE`/`FALSE`.
- Preserve GTFS IDs, parent station references, directional shapes and ordered distances.
- Document estimated times and platform locations. Validator success does not verify operations.
- Preserve OSM attribution. The MapHub geometries are author-created.
- Keep secrets and private data out of commits and external tools.
- Commit only on explicit request. Push, PR creation and merge each require authorization.

## Attribution

The shared agent workflow and skills were adapted from
[transit_expansion_employment_sp](https://github.com/rafapereirabr/transit_expansion_employment_sp).

For specialized tasks, consult `.agents/WORKFLOW_QUICK_REF.md` for the GTFS skill catalog.
