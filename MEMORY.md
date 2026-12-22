# Durable decisions / Decisões

- Main (2026–2027) and future (2028–2031) products are separate. Service IDs include period and route.
- Nova Suíça uses a parent station and directional platforms. Platform positions and transfer
  times are modeled estimates based on a local OSM extract and the project sketch.
- Travel times use distance along the shape and assumed commercial speeds.

- The current L2 runs Amazonas–Nova Suíça; the future L2 extends to Barreiro.
- Intermediate dwell is assumed to be 30 seconds. Commercial speed includes dwell;
  the generator allocates the remaining time to movement along the shape.
- Panel-based segment estimates use differences between displayed arrival forecasts.
  They cannot independently identify dwell or instantaneous speed.
- Em 22/12/2026, 14 rodadas remotas foram integradas em `data-raw/painel/`
  a partir dos CSVs originais baixados pelo Chrome local. O manifesto de importação
  registra tamanho e SHA-256. Previsões relativas usam o relógio observado.
- Em 18/12/2026, o usuário autorizou implementar releases e o pipeline `{targets}`.
  O principal (`metro_bh.zip`) cobre 10/02/2026–31/12/2027; o futuro fica separado
  (`metro_bh_future.zip`), com a L2 completa projetada desde 01/01/2028 até 2031.
- Novo Eldorado: cerimônia em 09/02/2026, abertura pública em 10/02, gratuidade em
  10–11/02. A série começa em 10/02. A L1 inclui Nova Suíça desde 03/07.
- Por decisão do usuário, a L2 é representada desde 04/07/2026, sem reconstruir
  a tarde inaugural; primeiro serviço em 06/07, pois a fase assistida só atende
  dias úteis, 09h–16h. Em outubro: dias úteis, 05h15–23h. Desde 01/11: diária,
  05h15–23h. As fases inicial/parcial excluem 07/09 e 12/10/2026.
- Fechamentos pontuais de manutenção/reforma foram dispensados pelo usuário.
  2024–2025 ficam para a próxima etapa, investigando fases prolongadas de via
  singela e velocidade reduzida. O experimento `202512` (intenção: 2025 inteiro)
  foi desconsiderado como fonte, preservando seus arquivos.
- Distribuição definida: GitHub. A execução local gera edição versionada com os
  dois produtos, fontes/código efetivos, configuração, ambiente e checksums;
  conteúdo diferente exige outro `release_id`. Não publica nem faz commit.
- MobilityData 6.0.0 está em `tools/gtfs-validator-v6.0.0.jar` (fora do Git).
  Os dois produtos passaram sem erros; há avisos temporais no histórico, nenhum
  no futuro. A tentativa inicial falhou por restrição de rede; o download posterior
  e a validação funcionaram. Resultados: `quality_reports/2026-12-18_releases.md`.
- Em 22/12/2026, corrigido o leitor dos painéis para converter horários locais,
  offset `-03:00` e UTC `Z` para `America/Sao_Paulo`, rejeitando formatos desconhecidos.
  As distâncias agora vêm de `output/metro_bh.zip`, com verificação da viagem
  `current_L1_0_weekday`. Os dados existentes mantiveram os mesmos resultados.
- Em 22/12/2026, o usuário definiu que testes locais/binários/caches devem ficar
  fora do Git, mas relatórios, planos e aprendizados úteis devem permanecer no
  histórico mesmo antigos. Scripts reproduzíveis e fixtures seguem versionáveis;
  experiências ficam em `tests/local/` e saídas em `output/local/`. Diagnósticos
  anteriores ao targets foram arquivados em `quality_reports/validation/legacy_before_targets/`.
