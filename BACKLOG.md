# Backlog

- Confirm platform positions, transfer times and operational assumptions with authoritative data.
- Preserve attribution for OSM-derived geometry. The MapHub geometries are author-created.

## Releases históricas e futuras

- [x] Organizar `.gitignore` e resíduos locais; preservar testes/fixtures e arquivar auditorias/validações antigas em `quality_reports/validation/legacy_before_targets/`.

- [ ] Separar a identidade dos artefatos reproduzidos dos relatórios/logs variáveis da validação, para que revalidar o mesmo feed não bloqueie a reconstrução da mesma edição.
- [ ] Incluir no pacote somente os relatórios da execução atual, evitando arquivos residuais de períodos removidos. Esses dois pontos da revisão continuam pendentes; nesta etapa o usuário autorizou apenas fuso e painéis.

- [x] Elaborar e executar o [plano de releases e pipeline targets](quality_reports/plans/2026-12-18_releases_historicas_futuras.qmd).
- [x] Generalizar rede ativa, frequências e calendários por linha/período, com L1 sem/com Nova Suíça e fases da L2.
- [x] Implementar `{targets}`, feed principal 2026–2027 e cenário futuro 2028–2031 em ZIP separado; testar incrementalidade.
- [x] Preparar edição local versionada, manifesto, checksums, fontes/código efetivos, lockfile e relatórios do validador canônico.
- [ ] Publicar os artefatos no GitHub, conforme destino definido pelo usuário, em etapa própria de commit/push/release.
- [ ] Reconstruir 2024–2025 em próxima etapa, com fontes e fases prolongadas de via singela e velocidades reduzidas. Não inferir tempos ou frequências apenas da existência de via singela.
- [ ] Revisar hipóteses da L1 (janelas de pico, feriados e velocidades) e atualizar a extensão modelada de 2027 se novas estações/serviços forem confirmados.

## Package evaluation / Avaliação de pacotes

- [ ] **croquis** — Test SSFS conversion and operational modeling with the existing BH feed.
  The user observed that shapes cannot be uploaded in the app, road following does not cover
  railways, and stops are imported or selected from OSM via a polygon. Check whether the R
  interface can accept our existing shapes and stops, and whether round-trip conversion preserves
  parent stations, platforms, transfers, directional shapes and calendars.
- [ ] **GTFShift** — Test OSM geometry matching and `create_shapes_from_sf()` on
  Gameleira–Nova Suíça–Calafate. Compare with the author geometry and inspect parallel tracks,
  tunnels and station distances. Verify railway support before considering automated replacement.

## Operação e GTFS Realtime — 18/12/2026

- [x] Corrigir fuso UTC e usar o feed principal na análise dos painéis, com testes de conversão, referência ausente e independência do ZIP legado. Resultados das coletas preservados (693 pares utilizáveis).

- [x] Recuperar os 14 CSVs originais pelo Chrome local, comparar com as extrações
  e integrar em `data-raw/painel/` sem duplicar rodadas.

- [x] Examinar o [painel de Santa Efigênia](https://metrobh.bilhetagemdigital.com.br/painel-de-mensagem-variavel/metro/f06f0b25-9a50-43e8-8182-da3cec43de1f/F78221/Laranja/1/De%20Novo%20Eldorado%20para%20Vilarinho%2C0%2CDe%20Vilarinho%20para%20Novo%20Eldorado%2C1/f4b64c8e-d783-49f4-978c-ab55d49e4603/f2660a9f-8292-4307-8b22-154d11fdd1f2) durante a operação. O piloto mostrou previsões por composição ao minuto.
- [x] Comparar previsões em três pares de estações com as distâncias dos shapes. Ver `quality_reports/tempos_painel_20261217.md`.
- [ ] Ampliar a amostra manual para outros trechos e horários. Estimar tempos entre estações com intervalos de incerteza e registrar lacunas. O usuário decidiu dispensar contato com a ONBOARD nesta etapa.
- [ ] Concluir as janelas de 17 a 23/12/2026, revisar a cobertura por trecho e sentido e avaliar a calibração dos tempos comerciais. A parada permanece uma hipótese de 30 segundos.
- [ ] Avaliar protótipo GTFS Realtime `VehiclePositions` e, se houver previsões confiáveis, `TripUpdates`. Verificar associação com viagens e frequências do GTFS estático, timestamps, dados desatualizados e validação protobuf. Identificar o produto como experimental e documentar a origem e as limitações.
