# Tempos estimados pelo painel — piloto de 17/12/2026

Foram transcritas previsões visíveis em seis painéis da L1, acessados pelos links do [site do Metrô BH](https://www.metrobh.com.br/va-de-metro/), entre 05h55 e 05h56. As previsões de uma mesma composição e sentido foram comparadas em pares de estações consultados com diferença de até um segundo no relógio exibido. As distâncias vêm do shape do GTFS estático do projeto.

| Trecho | Distância (km) | Previsões pareadas | Mediana (min) | Velocidade implícita (km/h) |
| --- | ---: | ---: | ---: | ---: |
| Carlos Prates → Lagoinha | 1,72 | 2 | 2,0 | 51,7 |
| Lagoinha → Carlos Prates | 1,72 | 3 | 3,0 | 34,5 |
| Santa Tereza → Horto Florestal | 1,70 | 3 | 3,0 | 34,1 |
| Horto Florestal → Santa Tereza | 1,70 | 2 | 4,5 | 22,7 |
| Santa Inês → José Cândido da Silveira | 1,34 | 3 | 3,0 | 26,9 |
| José Cândido da Silveira → Santa Inês | 1,34 | 2 | 3,0 | 26,9 |

O tempo de cada par é a diferença entre os horários previstos de chegada. A velocidade implícita é a distância do shape dividida pela mediana desses tempos. Como o intervalo é de chegada a chegada, ele inclui a parada na estação de origem.

## Limitações

As previsões são arredondadas ao minuto e podem mudar. Uma diferença de um minuto altera bastante a velocidade estimada nesses trechos. A amostra é pequena, concentra-se em um horário e pode refletir o modelo interno do painel. O resultado não mede velocidade instantânea nem permite separar tempo em movimento e tempo de parada. A associação pelo número exibido é uma hipótese a verificar.

## Reprodução

Os dados transcritos estão em `tests/fixtures/painel_trechos_20261217.csv`. Com o feed atual gerado, execute no console do R

```r
source("tests/analyze_panel_segments.R")
```

Os parâmetros operacionais do feed permanecem inalterados enquanto a amostra é ampliada.
