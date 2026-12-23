# Feeds históricos de 2024 e 2025 — 23/12/2026

Gerados [metro_bh_2024.zip](../output/metro_bh_2024.zip) e
[metro_bh_2025.zip](../output/metro_bh_2025.zip), integrados ao `{targets}` e à edição
local `output/releases/2026.12.23.4/`. Commit e push autorizados posteriormente;
a publicação de GitHub Release permanece uma etapa separada.

## Conteúdo

Cada ZIP cobre de 01/01 a 31/12 do respectivo ano, com 19 estações na L1
Eldorado–Vilarinho. Novo Eldorado, Nova Suíça e toda a L2 estão ausentes.
Shapes são direcionais e cortados nos terminais de cada padrão; IDs das estações
antigas são preservados. Mudanças apenas de plataforma não alteram a oferta.

A reconstrução usa as fases e os intervalos do inventário de evidências, com as
fronteiras e janelas aprovadas. Planos diários idênticos compartilham um serviço,
ativado por `calendar_dates` sobre calendário semanal zerado. São 14 planos em
2024 e 28 em 2025. Há exatamente um plano ativo por dia: exceções não duplicam a
operação habitual. Sábado tem pico matinal; feriados nacionais e religiosos de BH
usam o tipo domingo, aplicado à linha inteira como hipótese. Pontos facultativos
não são feriados automáticos, nem se aplicou feriado exclusivo de Contagem.

Baldeações obrigatórias são representadas por viagens separadas, com término e
reinício em Central, Santa Tereza, Carlos Prates, Horto ou Calafate conforme fase.
Não há nova plataforma nem tempo de caminhada específico sustentado por fonte;
a troca usa o mesmo stop da estação, sem tempo adicional fixo inventado. Nos
extras parciais, a troca só é necessária para prosseguir além do destino do extra.

## Extras e oferta agregada

| Fase | Serviço principal no pico | Extra estimado | Oferta média no trecho reforçado |
|---|---|---|---|
| 25/01–02/02/2025, úteis | Segmentos via Carlos Prates, 16 min | Central–Vilarinho, 16 min | 8 min |
| 28/06–06/07/2025, úteis | Segmentos via Horto, 15 min | Eldorado–Santa Efigênia, 15 min | 7,5 min |
| 19–27/07/2025, úteis | Integral, 12 min | Eldorado–Central, 20 min | 7,5 min, com espaçamento variável |
| 04–21/10/2025, úteis | Segmentos via Calafate, 15 min | Central–Vilarinho, 15 min | 7,5 min |
| 19–23/11/2025, úteis exceto 20 | Integral, 22 min | Eldorado–Central, 22 min | 11 min |

A oferta média resulta da soma das taxas, não da soma dos intervalos. Em julho:
`1/720 + 1/1200 = 1/450`. Não se configurou um integral de 7,5 min mais um extra.
Fases, partidas, retornos simétricos e defasagem dos extras são hipóteses de grade,
expressas por `frequencies.exact_times=1`, sem alegar horários observados. A oferta
agregada não garante espaçamento uniforme ou sincronização de baldeações; início
e fim das janelas também afetam a contagem finita de partidas.

A velocidade comercial permanece 39,5 km/h, incluindo as paradas intermediárias
assumidas de 30 s. Não foi adicionado atraso histórico nem velocidade reduzida
sem parâmetro por trecho/período. Serviço habitual é hipótese nas lacunas; este
produto não reconstrói todos os incidentes, eventos ou manutenções dos anos.

## Verificação executada

- `Rscript R/build_gtfs.R`: pipeline completo e edição local.
- `python3 tests/check_feed.py`: relações e fronteiras dos produtos existentes.
- `tests/check_historical.py`, também chamado pelo pipeline: 731 datas, ativação
  exclusiva, ausência de estações novas, dois sentidos e 38 casos de serviço.
  Todos os segmentos têm oferta em todas as faixas de cada plano distinto;
  conferidos tempos comerciais e paradas de todos os templates.
- Auditoria R de chaves, calendários, hierarquia, tempos e distâncias: sem problemas.
  Testes existentes de dwell e imutabilidade/recuperação de edição passaram.
- MobilityData 6.0.0: 48 casos, um por plano histórico (14 + 28), cinco fases do
  principal e uma do futuro. **Nenhum erro**. Há avisos temporais esperados:
  `expired_calendar` nas fases já terminadas em relação à data de referência,
  `feed_expiration_date30_days` perto do fim de 2024 e
  `trip_coverage_not_active_for_next7_days` no produto principal. Não se modificou
  a operação histórica para eliminar esses avisos.
- Diagnóstico espacial histórico: EPSG:31983, 18 segmentos positivos, maior
  afastamento de estação à geometria de 26,2 m. Shapes parciais passaram na
  auditoria de distâncias e ordenação.
- Comparação com `2026.12.18.1`: principal e futuro diferem apenas em
  `feed_info.txt`, pela versão desta edição; tabelas operacionais idênticas.

Os diagnósticos `resolved_windows.csv`, `active_dates.csv` e `segment_offer.csv`
ficam em `output/build/historical_<ano>/` e são preservados na edição, junto aos
relatórios canônicos, código, fontes, configuração e checksums. O validador agora
retorna somente os diretórios dos casos desta execução, evitando incluir casos
antigos residuais. A questão separada de logs variáveis na identidade de uma
edição reproduzida continua no backlog.

Snapshots locais de preparação foram preservados. Somente `2026.12.23.4` foi
selecionada para o commit desta entrega, com JSONs/logs e checksums completos,
sem HTMLs nem o experimento legado de 2025. O URI de entrada do validador foi
tornado relativo ao projeto, sem alterar seus achados. Alterações locais
preexistentes e experimentos não foram incluídos no commit.
