# GTFS Metrô BH

Feed GTFS de estudo para as linhas 1 e 2 do Metrô de Belo Horizonte. Os cenários são projeções não oficiais.

## Cenários

| Período | Linha 1 | Linha 2 |
| --- | --- | --- |
| 03/07/2026 a 31/12/2027 | Novo Eldorado – Vilarinho, via Nova Suíça | Amazonas – Nova Suíça |
| 01/01/2028 a 31/12/2031 | Mesmo traçado | Barreiro – Nova Suíça |

![Traçados e estações das linhas 1 e 2 nos cenários de 2026 e 2028](tests/plot.png)

Os ZIPs em `output/` incluem os dois cenários separadamente e um feed combinado com calendários distintos.

## Reproduzir

Abra o projeto no seu ambiente R (por exemplo, Positron) e use a raiz do projeto como diretório de trabalho. Instale os pacotes necessários uma vez, pelo console do R. O sistema também deve disponibilizar a ferramenta `zip`.

```r
install.packages(c("sf", "dplyr", "purrr", "lwgeom"))
```

Para gerar os feeds e executar os testes em R, rode

```r
source("R/build_gtfs.R")
source("tests/test_audit.R")
```

O script escreve as tabelas em `output/current`, `output/future` e `output/feed`, além dos ZIPs. A verificação adicional `python3 tests/check_feed.py` pode ser executada no terminal com Python 3 e usa apenas a biblioteca padrão.

## Fontes e geometria

- `data-raw/Linha_1.geojson` e `Linha_2_fase_1.geojson` são exportações dos mapas do autor no MapHub. Os pontos identificam estações e as linhas representam trechos entre estações.
- O trecho Gameleira–Calafate é percorrido com a parada intermediária de Nova Suíça, projetada sobre a geometria. Uma seção local foi substituída pela via do OSM e conectada ao traçado do mapa.
- `data-raw/nova_suica.osm` contém o [nó da estação](https://www.openstreetmap.org/node/12214028261) e a [via 403955211](https://www.openstreetmap.org/way/403955211), extraídos do arquivo OSM local usado no protótipo. © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), ODbL.
- A estação de Nova Suíça é uma `parent_station` (`location_type=1`). No cenário futuro, quatro plataformas direcionais (`location_type=0`) apontam para ela. O cenário atual também atende as duas plataformas da L2. O OSM consultado identifica a estação e a via, mas não fornece quatro plataformas cadastradas. As posições, códigos e sentidos das plataformas são aproximações de modelagem.
- O trecho final projetado da L2 foi conectado à área da estação por uma ligação simplificada.

## Hipóteses operacionais

As velocidades médias são 39,5 km/h na L1 e 38 km/h na L2, sem tempo adicional de parada. As frequências são de 7,5 minutos nos picos de dias úteis e 15 minutos nos demais períodos. As transferências em Nova Suíça usam 30 segundos para plataformas adjacentes do mesmo lado e 60 segundos para os demais pares. Esses tempos são estimativas, incluindo a atribuição dos lados.

## Código e validação

- `R/geometry.R` reúne as funções de leitura, junção, projeção e ajuste dos traçados.
- `R/feed.R` constrói as tabelas GTFS de cada cenário.
- `R/build_gtfs.R` configura os cenários e grava os arquivos.

Os três ZIPs foram verificados com o MobilityData GTFS Validator 6.0.0, sem avisos nas datas de referência de cada cenário. A validação verifica a conformidade do feed e não confirma os tempos de viagem ou a disposição física das plataformas.

Para repetir a validação com o JAR local do validador, execute, por exemplo

```sh
java -jar /caminho/gtfs-validator-v6.0.0.jar -i output/metro_bh.zip -o output/validation/metro_bh -svu -c BR -d 2026-07-03
```

Referência para a estrutura de estações e transferências [GTFS Schedule Reference](https://gtfs.org/documentation/schedule/reference/).

## Segmentos e auditoria

O build grava `output/segments.gpkg` com um segmento por par de estações, distâncias e
afastamentos das paradas. A auditoria em `output/audit/` verifica referências, chaves,
hierarquia, ordenação e limites das distâncias. Registros idênticos são consolidados e conflitos
de chave interrompem a geração.

As hipóteses operacionais estão em `R/service_spec.R` e as fontes em
`data-raw/source_register.csv`. Ajuste a especificação para alterar velocidades, janelas e
transferências. As datas dos cenários devem ser mantidas sem sobreposição.

## Workflow de agentes

`AGENTS.md` e `CLAUDE.md` compartilham as instruções de projeto. As skills em
`.agents/skills/` têm procedimentos em inglês e português. Os adaptadores de Claude Code ficam
em `.claude/skills/`. A referência rápida está em `.agents/WORKFLOW_QUICK_REF.md`.

O workflow foi adaptado de
[transit_expansion_employment_sp](https://github.com/rafapereirabr/transit_expansion_employment_sp).
A segmentação e a auditoria foram inspiradas nas funções `split_lines.R`, `gtfs.R` e
`rail_feeds.R` daquele projeto.

As skills especializadas incluem `gtfs-audit`, `spatial-qa`, `service-scenarios`, `osm-match` e `routing-smoke`. Consulte a referência rápida para o catálogo completo.
