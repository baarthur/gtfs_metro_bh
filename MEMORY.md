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
- Em 22/12/2026, o usuário autorizou levantar evidências para 2024–2025.
  Inventário em `data-raw/historical_service/`: 59 regras e 20 fontes; leitura em
  `quality_reports/2026-12-22_evidencias_2024_2025.md`. Não é calendário completo.
  Preservar revisões (agosto/2024 e outubro/2025), conflitos de início e frequências
  agregadas dos extras. Via singela não sustenta velocidade nem atraso deduzido.
  Geração histórica e hipóteses para lacunas continuam pendentes.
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

- Em 23/12/2026, para 2024–2025, o usuário priorizou intervalos e dispensou
  mudanças apenas de plataforma. Exceções pontuais podem usar `calendar_dates`;
  diferenças pequenas de início não justificam pesquisa extensa. Aceitas as
  hipóteses de datas e pico no adendo do plano de evidências. Pesquisa adicional
  sobre lentidão registrada em `travel_time_evidence.csv`, sem velocidade
  histórica calibrada. O usuário autorizou extras parciais com partidas estimadas
  para reproduzir a oferta por trecho e decidiu manter a velocidade assumida da
  L1 (39,5 km/h), sem reduções históricas adicionais. Documentar as estimativas e
  conferir a oferta agregada para evitar duplicação.

- Em 23/12/2026, implementados `metro_bh_2024.zip` e `metro_bh_2025.zip`,
  integrados ao `{targets}` e à edição local `2026.12.23.4`. Rede histórica com
  19 estações, sem NEL/NVS/L2; regras em `R/service_spec.R`. Planos diários
  ativados por `calendar_dates`, incluindo sábados e feriados assumidos de BH.
  Extras e retornos usam grade estimada (`exact_times=1`). Julho/2025 combina
  integral de 12 min e extra de 20 min: 7,5 min como média, não espaçamento fixo.
  Fases com baldeação exigem viagens separadas. Tempos mantêm 39,5 km/h.
  Verificação cobre 731 dias e 38 casos específicos nos dois sentidos;
  MobilityData 6.0.0 passou em 48 datas/planos sem erros. Há avisos temporais.
  Principal/futuro mantêm todas as tabelas operacionais anteriores; só muda a
  versão em `feed_info`. Relatório: `quality_reports/2026-12-23_feeds_historicos.md`.

- A limpeza de HTML foi enviada em `d42ee1f`. Na entrega histórica para GitHub,
  snapshots novos excluem HTMLs e o experimento `R/write_feed_2025.R`; JSONs/logs
  mantêm os achados e usam URI de entrada relativa, sem caminho pessoal local.
  Somente a edição `2026.12.23.4` foi selecionada para o commit dos históricos;
  snapshots intermediários permanecem locais. A mensagem de release está em
  `quality_reports/releases/2026.12.23.4.md`; publicação de release não autorizada.
