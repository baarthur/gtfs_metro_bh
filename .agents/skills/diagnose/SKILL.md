---
name: diagnose
description: Diagnose a failed, stale, slow, or substantively wrong feed build or targets target and identify the root cause. Read-only unless the user asks for a fix. Investigar a causa de falhas em scripts, feeds ou pipelines.
---

# Diagnose a build or target

1. Record the build or target name, expected behavior, observed behavior, and most recent relevant change.
2. Read `AGENTS.md`, relevant `MEMORY.md` cautions, the build command, upstream functions, and downstream expectations.
3. Inspect build logs and inputs. For targets pipelines, inspect metadata and `tar_outdated()` where safe.
4. Reproduce with the smallest diagnostic scope. Do not start a multi-hour R5 build merely to obtain
   an error already present in metadata.
5. Separate root cause from symptoms and contributing conditions. Test competing hypotheses with
   read-only or temporary diagnostics.
6. Report evidence, confidence, affected scope, and a proposed fix/verification plan.

Stop after diagnosis unless implementation was requested.

## Language / Idioma

Use the user's language. In Portuguese, retain established technical terms such as GTFS, shape, stop, feed and transfer. Em português, responda em português e preserve os identificadores do código.

## Procedimento em português

1. Registre o comportamento esperado e o observado no build ou target.
2. Examine funções, entradas, logs e dependências. Reproduza com o menor exemplo útil.
3. Teste causas concorrentes e separe a causa dos sintomas.
4. Informe evidências, escopo e proposta de correção. Só corrija mediante solicitação.
