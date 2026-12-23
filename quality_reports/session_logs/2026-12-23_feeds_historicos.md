# Implementação dos históricos — 23/12/2026

Usuário autorizou executar após aceitar os extras estimados e manter a velocidade.
Aplicados `service-scenarios` e `gtfs-audit`; plano em
`quality_reports/plans/2026-12-23_feeds_historicos.qmd`.

Implementadas regras em `R/service_spec.R`, construção em `R/historical_feed.R`,
produtos/diagnósticos/testes em `_targets.R` e edição em `R/release_spec.R`.
Exceções selecionam um plano por dia; não se somam ao habitual. Serviços partidos
nas baldeações e extras separados, com taxas verificadas para não duplicar oferta.
Foram rejeitados: inventar plataforma histórica, usar intervalo como tempo de
viagem, aplicar velocidade reduzida sem parâmetro e somar frequência agregada a
um integral já reforçado. Julho combina 12 e 20 min para média de 7,5, irregular.

Os retornos dos extras, partidas e aplicação dos feriados de BH à linha são
hipóteses explícitas. Não aplicados pontos facultativos nem feriado exclusivo de
Contagem. Fonte municipal não foi tomada como prova da programação do metrô.

Validação ampliada em uma data por plano (42 históricos) e seis casos existentes:
48 execuções canônicas sem erros, com avisos temporais. Testes próprios cobrem
731 dias e 38 casos nos dois sentidos; auditorias, dwell e testes existentes
passaram. Principal/futuro comparados à edição anterior: só `feed_info` mudou.
Detalhes em `quality_reports/2026-12-23_feeds_historicos.md`.

O empacotamento da validação foi restringido aos casos executados, para não incluir
relatórios residuais. Logs de execução variáveis ainda afetam o mesmo release ID;
esse problema anterior permanece pendente. A edição inicial desta implementação
`.1` foi preservada; a final é `2026.12.23.2`. A edição de 18/12 e mudanças locais
anteriores foram preservadas. Nenhum commit/push/publicação.
