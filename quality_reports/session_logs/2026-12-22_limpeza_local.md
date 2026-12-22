# Higiene de arquivos locais e preservação do histórico

O usuário autorizou ignorar testes locais/binários e remover resíduos, preservando
relatórios e aprendizados úteis mesmo antigos.

## Organização

- `.gitignore` agora distingue caches, binários baixados, pastas de experimentos
  (`tests/local/`) e resultados locais (`output/local/`, build e validação).
- Scripts reproduzíveis, fixtures, fontes, planos, relatórios e releases não foram
  ignorados. O ZIP experimental de 2025 foi mantido localmente e passou a ser ignorado.
- Relatórios anteriores em `output/validation/` (nove arquivos) e auditorias de
  `output/audit/` (três CSVs) foram arquivados sem alterar os bytes em
  `quality_reports/validation/legacy_before_targets/`, com contexto e SHA256SUMS.
  Os três CSVs rastreados aparecem como removidos do caminho antigo e estão
  disponíveis no novo caminho para o próximo commit; nada foi adicionado ao index.
- Removidos 30 TXT GTFS das pastas obsoletas current/future/feed e dois `.DS_Store`.
  Nenhuma fonte, coleta, teste ou arquivo de edição finalizada foi apagado.
- A visualização manual grava `output/local/metro_bh_preview.png`. A imagem histórica
  `tests/plot.png` permaneceu intacta.

## Verificação

- `git check-ignore --no-index`: dez caminhos locais ignorados e 98 caminhos de
  fontes, histórico e produtos mantidos, incluindo todos os arquivos da edição.
- Verificados 12 checksums dos diagnósticos arquivados e 84 da release 2026.12.18.1.
- `python3 tests/check_feed.py`, `Rscript tests/test_panel_import.R` e
  `Rscript tests/manual_viz.R` aprovados. A última execução gerou somente o preview
  local; não criou Rplots.pdf nem alterou a imagem histórica.
- `git diff --check` aprovado. Feeds, pipeline de geração e hipóteses operacionais
  não foram modificados ou reexecutados nesta limpeza. Não houve commit/publicação.
