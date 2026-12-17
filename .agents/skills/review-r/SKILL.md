---
name: review-r
description: Review R code, GTFS generation, spatial operations and targets-pipeline changes for correctness, reproducibility, spatial/data risks, and maintainability. Use for read-only review; do not fix unless asked. Revisar código R, geometria, GTFS e reprodutibilidade.
---

# Review R

1. Read `AGENTS.md`, `.agents/rules/r-code.md`, and `.agents/rules/feed-verification.md`.
2. Inspect the requested files, their callers in `R/build_gtfs.R` or `_targets.R` when present, relevant tests/audits, and the diff.
3. Prioritize findings by severity: correctness/data loss, confidentiality, broken DAG or
   reproducibility, methodological validity, performance, then maintainability.
4. Check join cardinality, filters, missingness, units, CRS, service dates/time zones, Arrow
   collection, target dependencies, file targets, stochastic seeds, and output schemas as relevant.
5. Cite file and line. Explain the failure mode and smallest credible remediation.
6. Report verification that was actually run. If none was run, say so.

Return findings first. Do not edit code, rebuild long targets, or change analytical choices during a
review unless the user explicitly expands the task.

## Language / Idioma

Use the user's language. In Portuguese, retain established technical terms such as GTFS, shape, stop, feed and transfer. Em português, responda em português e preserve os identificadores do código.

## Procedimento em português

1. Leia as regras de R e de verificação. Examine o código, seus chamadores e testes.
2. Priorize correção, perda de dados, reprodutibilidade e validade espacial.
3. Verifique chaves, cardinalidade, unidades, CRS, datas, hierarquia GTFS e distâncias.
4. Cite arquivo e linha, explique a falha e proponha a menor correção. Informe os testes executados.
5. Preserve o caráter de revisão até haver pedido de edição.
