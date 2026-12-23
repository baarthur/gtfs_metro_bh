# Evidências operacionais de 2024–2025

Inventário consultado em 22/12/2026 para futura reconstrução histórica. Não é
configuração executável nem prova de cobertura integral dos dois anos.

- `evidence_2024_2025.csv`: uma linha por regra de oferta/plataforma e faixa.
- `sources_2024_2025.csv`: fontes públicas, datas e classificação da origem.
- Leitura e conflitos: [relatório](../../quality_reports/2026-12-22_evidencias_2024_2025.md).

## Como interpretar

Datas ISO são inclusivas e expressam a abrangência informada pela fonte, inclusive
quando há conflito ou revisão posterior. `day_filter` restringe os dias dentro da
faixa: `uteis` significa segunda a sexta; exclusões de feriados são explícitas
quando relevantes. Os filtros e horários são descritivos, não expressões para
execução pelo pipeline. Feriados locais ainda precisam de calendário próprio.

`time_window` mantém `pico`, `fora_pico` ou `dia_inteiro` se a fonte não dá horas.
Não aplicar automaticamente as horas do serviço habitual a uma fase excepcional.
As janelas explícitas seguem o horário local de Belo Horizonte. `headway_secs`
é o intervalo entre trens em segundos; vazio significa não quantificado.

`service_segment` descreve o trecho atendido pela regra, não necessariamente o
local da obra. Os nomes mantêm a nomenclatura das fontes; Horto/Horto Florestal
referem-se à mesma estação. A direção só é conhecida quando explicitada no texto
ou no trecho orientado. Não completar o sentido inverso sem revisão.

`transfer` admite `sim`, `nao`, `condicional` e `nao_informado`. Baldeação
condicional significa troca exigida de quem embarcou em um serviço parcial e
pretende continuar. Uma indicação de via única não implica baldeação, intervalo,
velocidade ou acréscimo de tempo dedutíveis. `single_track_stations` identifica
estações/trechos citados, sem atribuir plataforma física ou track ID.

`source_ids` usa `;` para referências ao registro de fontes. Nenhum texto integral
de terceiros é reproduzido. `source_type` distingue comunicado primário,
reprodução atribuída e reportagem. Duas notícias podem reproduzir o mesmo
comunicado: isso não comprova execução independentemente.

`evidence_status`:

- `anunciado`: regra divulgada; execução e término não comprovados para cada dia.
- `corroborado_na_data`: relato contemporâneo na data indicada em `notes` ou na
  publicação. Não comprova todo o intervalo listado.
- `limite_pendente`: início, aplicação aos dias ou outra fronteira exige resolução.
- `referencia`: descrição habitual na data da publicação; não é calendário anual.

`superseded_by` identifica revisão parcial e sua abrangência. **Não juntar todas
as linhas como se fossem serviços simultâneos**: primeiro aplicar as revisões nos
dias coincidentes. A versão anterior permanece para rastreabilidade. O campo
`scope` separa fases de reforma, contextos pontuais e referência habitual.
Sobreposição de oferta agregada e serviços parciais também não representa oferta
adicional a ser somada: faltam tabelas de partidas para decompor esses padrões.

Não existem velocidades numéricas históricas sustentadas por estas fontes.
A seleção não é exaustiva de fechamentos, operações de eventos, greves ou todos
os fins de semana. Ausência de registro não equivale a serviço habitual.


## Complemento de tempos — 23/12/2026

`travel_time_evidence.csv` reúne cinco registros sobre tempos e circulação lenta,
com fontes próprias e limites de uso. Inclui referência de 2023 apenas para
contexto; não integra as 59 regras do inventário inicial. Nenhum valor foi
adotado como velocidade ou tempo operacional de 2024–2025.


## Uso na geração

As hipóteses aprovadas foram implementadas em `R/service_spec.R`, sem converter
este inventário descritivo em configuração automática. O pipeline gera históricos
anuais com cobertura de todos os dias; nas lacunas, serviço habitual assumido.
Os feriados nacionais e religiosos de BH são aplicados à linha como hipótese,
sem adicionar o feriado exclusivo de Contagem nem pontos facultativos. Fontes
calendáricas consultadas em 23/12/2026: [PBH 2025](https://sufis.pbh.gov.br/index.php?id=295&option=com_content&view=article)
e [calendário Comtur/PBH 2024](https://prefeitura.pbh.gov.br/sites/default/files/estrutura-de-governo/belotur/2024/calendario-comtur-bh-2024-atualizado23-05.pdf).
Esses calendários são referências de datas civis, não prova de escala do metrô.
`resolved_windows.csv`, `active_dates.csv` e `segment_offer.csv`, em
`output/build/historical_<ano>/` e no pacote da edição, registram as decisões
executadas e a oferta média por segmento, por sentido.
