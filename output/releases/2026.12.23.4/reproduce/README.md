# GTFS Metrô BH

Feed GTFS de estudo para as linhas 1 e 2 do Metrô de Belo Horizonte. Os cenários são reconstruções e projeções não oficiais.

## Períodos e produtos

| Período | L1 | L2 Nova Suíça–Amazonas |
| --- | --- | --- |
| 01/01 a 31/12/2024 | Eldorado–Vilarinho, fases documentadas de reforma | Ausente |
| 01/01 a 31/12/2025 | Eldorado–Vilarinho, fases documentadas de reforma | Ausente |
| 10/02 a 02/07/2026 | Novo Eldorado–Vilarinho, sem Nova Suíça | Ausente |
| 03/07/2026 | Nova Suíça passa a integrar a L1 | Dia da inauguração omitido na L2 por decisão de modelagem |
| 04/07 a 30/09/2026 | Com Nova Suíça | Dias úteis, 09h–16h; primeiro serviço no dia 06/07 |
| 01/10 a 31/10/2026 | Com Nova Suíça | Dias úteis, 05h15–23h |
| 01/11/2026 a 31/12/2027 | Com Nova Suíça | Diária, 05h15–23h; 2027 estende a rede modelada |
| 01/01/2028 a 31/12/2031 | Com Nova Suíça | **Projeção** da L2 completa Nova Suíça–Barreiro |

`output/metro_bh_2024.zip` e `output/metro_bh_2025.zip` contêm os históricos anuais.
`output/metro_bh.zip` reúne os serviços de **2026–2027** em um feed, com calendários
por linha/fase. `output/metro_bh_future.zip` contém **somente a projeção de 2028–2031**.
A data exata de 01/01/2028 é uma hipótese; as fontes anunciam conclusão em 2028.
Os arquivos antigos `metro_bh_current.zip` e `metro_bh_202512.zip` não são gerados
pelo pipeline novo nem devem ser usados como produtos desta série.

A configuração está em `R/service_spec.R`; a edição e os produtos estão em
`R/release_spec.R`. A operação assistida e outubro excluem os feriados de
07/09 e 12/10/2026 registrados em `data-raw/calendars/service_exceptions.csv`.
Fechamentos pontuais de obras e manutenção foram dispensados pelo usuário.
Os históricos usam as fases do [inventário de evidências](quality_reports/2026-12-22_evidencias_2024_2025.md).
As regras executáveis e hipóteses ficam em `R/service_spec.R`; a construção está
em `R/historical_feed.R`. Planos diários idênticos compartilham `service_id` e são
ativados apenas nas datas de `calendar_dates`; não se somam exceções ao plano base.
Sábados têm pico matinal, enquanto domingos/feriados têm serviço habitual de
15 minutos. O calendário nacional e de BH é aplicado à linha como hipótese;
pontos facultativos não viram feriados automaticamente.

Nos trechos com baldeação obrigatória, as viagens terminam e recomeçam na estação
de troca. Extras são padrões parciais, com partidas estimadas e retorno simétrico
assumido. Em julho/2025, integral de 12 minutos mais extra de 20 resulta em média
agregada de 7,5 minutos no trecho reforçado, com espaçamento variável. Os históricos
usam `frequencies.exact_times=1` para expressar a grade estimada, sem afirmar que
ela foi observada. A velocidade comercial permanece 39,5 km/h; mudanças apenas
de plataforma são ignoradas. Nas lacunas, usa-se o serviço habitual como hipótese,
sem reconstruir todos os incidentes, eventos ou manutenções dos dois anos.

## Reproduzir

Execute os comandos a partir da raiz do projeto, com R, Python 3 e a ferramenta
`zip` disponíveis. Instale as dependências em uma biblioteca R de sua escolha:

```r
install.packages(c("targets", "sf", "dplyr", "purrr", "lwgeom", "digest", "jsonlite"))
```

O arquivo `renv.lock` registra as versões R e dos pacotes desta implementação,
incluindo dependências transitivas. Com `renv` instalado, ele pode ser usado por
`renv::restore()`. As bibliotecas de sistema de `sf`/`lwgeom` também são necessárias;
seus números de versão entram no inventário de cada release.

```sh
Rscript R/build_gtfs.R
python3 tests/check_feed.py
```

A entrada chama `{targets}` e executa a auditoria, testes de serviços por data e os
testes R. O pipeline prepara as geometrias, ramifica os períodos, consolida os quatro
produtos e cria `output/releases/<release_id>/`. O pacote inclui os ZIPs, tabelas,
segmentos por período em GPKG, diagnóstico da oferta histórica por trecho/data,
auditorias, relatório dos testes, manifesto,
`SHA256SUMS`, configuração resolvida, inventário de ambiente e cópias do código/fontes.
As fontes preservam a atribuição OSM e dos mapas do autor.

```r
targets::tar_manifest()    # Inspecionar comandos e ramificações.
targets::tar_outdated()   # Verificar dependências alteradas.
targets::tar_make(names = c(main_files, future_files, local_validation))
```

`_targets/` e `output/build/` são cache e área temporária, fora do Git. Os arquivos
finais ficam em `output/releases/` e serão versionados e distribuídos no GitHub,
com anexos de GitHub Releases. A geração **não publica**, não cria tags e não faz commit.
Para produzir uma edição com conteúdo diferente, altere `release_id` em
`R/release_spec.R`; a mesma edição recusa conteúdo diferente. Uma reconstrução
idêntica pode restaurar arquivos ausentes. Não edite manualmente arquivos finalizados.

O target `mobilitydata_validation` usa opcionalmente
`tools/gtfs-validator-v6.0.0.jar`, com Java disponível. Para obter essa versão:

```sh
mkdir -p tools
curl -L --fail -o tools/gtfs-validator-v6.0.0.jar https://github.com/MobilityData/gtfs-validator/releases/download/v6.0.0/gtfs-validator-6.0.0-cli.jar
```

Os relatórios HTML/JSON e `notices.csv` ficam em `output/build/mobilitydata/`.
HTMLs e pastas auxiliares de preview ficam apenas localmente; a edição inclui
JSONs e logs da validação, sem HTMLs ou scripts de experimentos legados.
O caminho local de entrada registrado pelo validador é convertido em URI relativa
ao projeto; os achados da validação são preservados.
O target bloqueia erros e preserva todos os avisos para revisão. Se o JAR estiver ausente,
registra `not_run` no relatório e no pacote; essa condição não equivale a validação
externa aprovada. Após colocar o JAR nesse caminho, a próxima execução o detecta
e valida os produtos em datas representativas de cada fase.

O pacote guarda o código efetivamente usado, inclusive alterações locais ainda
não commitadas. O manifesto registra o commit e a presença de alterações locais.
Os timestamps internos dos ZIPs são fixos para tornar seu empacotamento determinístico.

## Histórico e arquivos locais

Os testes automatizados, scripts reproduzíveis, fixtures e fontes ficam no Git.
Experimentos descartáveis podem ficar em `tests/local/`, e seus resultados em
`output/local/`; o gráfico de `tests/manual_viz.R` é salvo nessa pasta local.
Binários baixados, caches e saídas temporárias de validação também são ignorados.

`quality_reports/` preserva planos, relatos, diagnósticos e aprendizados, inclusive
antigos, com data e contexto. As auditorias e os relatórios do gerador anterior
estão em `quality_reports/validation/legacy_before_targets/`. As edições em
`output/releases/` preservam suas próprias evidências e checksums. Não confundir
um relatório antigo com validação dos feeds atuais. O ZIP experimental de 2025
permanece apenas localmente; os produtos principal e futuro continuam versionáveis.

## Fontes e geometria

- `data-raw/Linha_1.geojson` e `Linha_2_fase_1.geojson` são exportações dos mapas do autor no MapHub. Os pontos identificam estações e as linhas representam trechos entre estações.
- O trecho Gameleira–Calafate é percorrido com a parada intermediária de Nova Suíça, projetada sobre a geometria. Uma seção local foi substituída pela via do OSM e conectada ao traçado do mapa.
- `data-raw/nova_suica.osm` contém o [nó da estação](https://www.openstreetmap.org/node/12214028261) e a [via 403955211](https://www.openstreetmap.org/way/403955211), extraídos do arquivo OSM local usado no protótipo. © [OpenStreetMap contributors](https://www.openstreetmap.org/copyright), ODbL.
- A estação de Nova Suíça é uma `parent_station` (`location_type=1`). No cenário futuro, quatro plataformas direcionais (`location_type=0`) apontam para ela. O cenário atual também atende as duas plataformas da L2. O OSM consultado identifica a estação e a via, mas não fornece quatro plataformas cadastradas. As posições, códigos e sentidos das plataformas são aproximações de modelagem.
- O trecho final projetado da L2 foi conectado à área da estação por uma ligação simplificada.

## Hipóteses operacionais

As velocidades comerciais assumidas são 39,5 km/h na L1 e 38 km/h na L2. O tempo de parada intermediária é uma hipótese de 30 segundos. O gerador desconta essas paradas do tempo total antes de distribuir o tempo em movimento pela distância. A L1 mantém a hipótese de 7,5 minutos nos picos de dias úteis e 15 minutos nos demais períodos; suas janelas e seu tratamento semanal de feriados não foram recalibrados nesta migração. A L2 usa 15 minutos, informados para a fase inicial e estendidos como hipótese para 2027 e a projeção de 2028. As transferências em Nova Suíça usam 30 segundos para plataformas adjacentes do mesmo lado e 60 segundos para os demais pares. Esses tempos são estimativas, incluindo a atribuição dos lados.

## Calibração pelos painéis

A amostragem dos painéis públicos está em andamento. Consulte [o procedimento](docs/panel_collection.md) e execute `source("tests/run_panel_analysis.R")` para gerar os pares e resumos em `output/panel_analysis/`. As estimativas usam diferenças entre previsões de chegada, com precisão limitada ao minuto. A duração da parada permanece uma hipótese.

## Código e validação

- `R/geometry.R` reúne as funções de leitura, junção, projeção e ajuste dos traçados.
- `R/feed.R` constrói as tabelas GTFS de cada cenário.
- `R/network.R` seleciona estações e geometrias por período.
- `R/release.R` empacota artefatos, executa verificações e protege edições finalizadas.
- `_targets.R` declara as dependências; `R/build_gtfs.R` inicia a execução.

Os três ZIPs da geração anterior haviam sido verificados com o MobilityData GTFS Validator 6.0.0. Esse resultado não se aplica automaticamente aos novos produtos; consulte `quality_reports/2026-12-18_releases.md` para o escopo efetivamente validado nesta migração. A validação verifica a conformidade do feed e não confirma os tempos de viagem ou a disposição física das plataformas.

Para repetir a validação com o JAR local do validador, execute, por exemplo

```sh
java -jar /caminho/gtfs-validator-v6.0.0.jar -i output/metro_bh.zip -o output/validation/metro_bh -svu -c BR -d 2026-07-03
```

Referência para a estrutura de estações e transferências [GTFS Schedule Reference](https://gtfs.org/documentation/schedule/reference/).

## Segmentos e auditoria

O pipeline grava GPKGs por período em `output/build/segments/`, com segmentos entre estações, distâncias e
afastamentos das paradas. A auditoria de cada produto em `output/build/main/` e `output/build/future/` verifica referências, chaves,
hierarquia, ordenação e limites das distâncias. Registros idênticos são consolidados e conflitos
de chave interrompem a geração.

As hipóteses operacionais estão em `R/service_spec.R` e as fontes em
`data-raw/source_register.csv`. Ajuste a especificação para alterar velocidades, janelas e
transferências. As fases de uma mesma linha devem evitar sobreposição indevida; linhas diferentes podem ter calendários simultâneos. As fontes operacionais e decisões estão no plano em `quality_reports/plans/2026-12-18_releases_historicas_futuras.qmd`.

## Workflow de agentes

`AGENTS.md` e `CLAUDE.md` compartilham as instruções de projeto. As skills em
`.agents/skills/` têm procedimentos em inglês e português. Os adaptadores de Claude Code ficam
em `.claude/skills/`. A referência rápida está em `.agents/WORKFLOW_QUICK_REF.md`.

O workflow foi adaptado de
[transit_expansion_employment_sp](https://github.com/rafapereirabr/transit_expansion_employment_sp).
A segmentação e a auditoria foram inspiradas nas funções `split_lines.R`, `gtfs.R` e
`rail_feeds.R` daquele projeto.

As skills especializadas incluem `gtfs-audit`, `spatial-qa`, `service-scenarios`, `osm-match` e `routing-smoke`. Consulte a referência rápida para o catálogo completo.
