# Primeira rodada da L1 — 17/12/2026

Uma visita a cada um dos 21 painéis públicos, entre 06h05 e 06h08, produziu 126 previsões exibidas. O relógio de Lagoinha foi registrado mais tarde após falha de navegação. Os dados estão em `data-raw/painel/round_20261217_0605.csv`.

O pareamento por número e sentido encontrou 108 pares adjacentes. Após excluir diferenças de consulta superiores a 30 segundos, tempos inválidos e pares com terminais, restaram 87 pares em 32 dos 40 trechos direcionais. O piloto ocorreu fora das janelas planejadas. A cobertura ainda é insuficiente para recalibrar o feed.

Execute `source("tests/run_panel_analysis.R")` no R para reproduzir os pares e os resumos em `output/panel_analysis/`. Os horários são previsões ao minuto. A diferença entre duas previsões pode refletir o modelo interno do painel e sofrer arredondamento. O número da composição pode reaparecer em outra viagem.

Foi adotada uma hipótese de 30 segundos por parada intermediária. O tempo comercial total continua definido pela velocidade assumida até haver cobertura suficiente. Os testes de duração, auditoria e o validador MobilityData passaram nos três feeds.
