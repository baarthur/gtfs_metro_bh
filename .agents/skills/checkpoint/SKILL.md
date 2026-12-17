---
name: checkpoint
description: Create a concise, durable cross-session handoff with decisions, verification, blockers, and the exact next action. Preparar a continuidade entre sessões com decisões e verificações.
---

# Checkpoint

1. Read the active plan, `git status`, relevant diff, and recent target/test results.
2. Create or update `quality_reports/session_logs/YYYY-MM-DD_description.md` from
   `templates/session-log.md`.
3. Record why key choices were made, what was verified, what remains uncertain, and the exact next
   command or decision.
4. Move durable corrections to `MEMORY.md` and unfinished tasks to `BACKLOG.md`; link them rather
   than duplicating long text.
5. Never include secrets, confidential values, identifiers, or machine-specific restricted paths.

A checkpoint does not commit or push.

## Language / Idioma

Use the user's language. In Portuguese, retain established technical terms such as GTFS, shape, stop, feed and transfer. Em português, responda em português e preserve os identificadores do código.

## Procedimento em português

1. Leia o plano, as alterações e os resultados dos testes.
2. Use `templates/session-log.md` para registrar decisões, alternativas, verificações e próximos passos.
3. Atualize `MEMORY.md` e `BACKLOG.md` conforme necessário. Omita dados privados. Não faça commit.
