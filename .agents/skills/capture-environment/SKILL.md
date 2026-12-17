---
name: capture-environment
description: Capture and check the existing R/renv environment for reproducibility and handoff without upgrading packages or rewriting analytical code. Registrar o ambiente R existente sem atualizar pacotes.
---

# Capture environment

1. Inspect `renv.lock`, `.Rprofile`, `renv/settings.json`, R version, and `renv::status()`.
2. Record `sessionInfo()` to a non-confidential project artifact agreed with the user, normally
   `quality_reports/environment/sessionInfo.txt`.
3. Report lockfile/library drift, unavailable repositories, system dependencies, Java/R5
   requirements, and relevant environment variables without printing secrets.
4. Do not call `renv::snapshot()`, `renv::restore()`, upgrade packages, or edit `renv.lock` without
   explicit authorization; these operations can materially change the environment.
5. If a clean restore is requested, perform it in a disposable environment and report the result.

## Language / Idioma

Use the user's language. In Portuguese, retain established technical terms such as GTFS, shape, stop, feed and transfer. Em português, responda em português e preserve os identificadores do código.

## Procedimento em português

1. Verifique versões do R, pacotes, dependências de sistema e arquivos de ambiente existentes.
2. Registre `sessionInfo()` sem segredos. Informe divergências de versões e requisitos de Java/GTFS.
3. Não atualize pacotes nem altere lockfiles sem autorização. Faça restaurações solicitadas em ambiente isolado.
