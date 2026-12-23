# Backlog

- Confirm platform positions, transfer times and operational assumptions with authoritative data.
- Preserve attribution for OSM-derived geometry. The MapHub geometries are author-created.

## Releases históricas e futuras

- [x] Organizar `.gitignore` e resíduos locais; preservar testes/fixtures e arquivar auditorias/validações antigas em `quality_reports/validation/legacy_before_targets/`.

- [ ] Separar a identidade dos artefatos reproduzidos dos relatórios/logs variáveis da validação, para que revalidar o mesmo feed não bloqueie a reconstrução da mesma edição.
- [x] Incluir no pacote somente os diretórios de validação dos casos da execução atual, evitando relatórios residuais de períodos removidos. A separação entre identidade dos artefatos e logs variáveis permanece pendente.

- [x] Elaborar e executar o [plano de releases e pipeline targets](quality_reports/plans/2026-12-18_releases_historicas_futuras.qmd).
- [x] Generalizar rede ativa, frequências e calendários por linha/período, com L1 sem/com Nova Suíça e fases da L2.
- [x] Implementar `{targets}`, feed principal 2026–2027 e cenário futuro 2028–2031 em ZIP separado; testar incrementalidade.
- [x] Preparar edição local versionada, manifesto, checksums, fontes/código efetivos, lockfile e relatórios do validador canônico.
- [ ] Publicar os artefatos no GitHub, conforme destino definido pelo usuário, em etapa própria de commit/push/release.
- [x] Implementar feeds anuais de 2024–2025 com fases documentadas, calendários e serviços parciais. Velocidade mantida em 39,5 km/h por decisão do usuário; lacunas usam serviço habitual assumido.
- [x] Levantar tabela inicial de evidências de 2024–2025: [relatório](quality_reports/2026-12-22_evidencias_2024_2025.md), 59 regras e 20 fontes em `data-raw/historical_service/`.
- [ ] Ampliar evidências históricas quando houver fontes (especialmente janeiro–julho/2024, fevereiro–maio/2025 e dezembro/2025). Fronteiras, janelas, feriados e retorno dos extras já têm hipóteses aprovadas nesta edição; cobertura documental completa e tempos observados continuam como melhoria futura.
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


## Refinamento histórico — 23/12/2026

O usuário dispensou pesquisa extensa por diferenças pequenas de data e aceitou
as hipóteses do adendo ao plano. Isso resolve as fronteiras antes pendentes como
hipóteses de modelagem, sem modificar as evidências originais. Ignorar mudanças
apenas de plataforma; priorizar intervalos e `calendar_dates`. Busca curta
adicional sobre lentidão concluída, sem parâmetros suficientes para calibrar
tempos históricos. O usuário decidiu manter a velocidade assumida da L1
(39,5 km/h) e incluir extras parciais com partidas estimadas. As decisões foram implementadas em `R/service_spec.R` e `R/historical_feed.R`,
com conferência de calendários e oferta agregada. A cobertura documental ainda
pode ser ampliada sem bloquear esta edição modelada.
