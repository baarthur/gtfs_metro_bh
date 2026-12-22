# Correção de fuso e referência dos painéis

Pedido: corrigir o fuso e a referência GTFS da análise dos painéis. O usuário
pediu explicação dos problemas dos relatórios, sem autorizar sua correção nesta etapa.

## Alterações

- `R/panel_times.R`: parser explícito de horários locais, offset `-03:00` e UTC `Z`,
  preservando instantes e convertendo para `America/Sao_Paulo`. Rejeita formatos
  desconhecidos e datas/horários inválidos em vez de ignorar sufixos.
- `panel_distances()` usa `output/metro_bh.zip` e informa erro claro quando a viagem
  `current_L1_0_weekday` não existe no feed indicado.
- Atualizado também o script de análise do piloto para o feed principal.
- Acrescentados testes de instantes equivalentes, classificação da janela,
  mudança de data UTC/local, previsões absolutas/relativas, formatos inválidos,
  execução sem ZIP legado e viagem ausente. Documentação atualizada.

## Verificação efetiva

- `Rscript tests/test_panel_import.R`: aprovado no diretório principal.
- Build `R/build_gtfs.R` em cópia temporária isolada: 39 targets concluídos,
  testes Python/R do pipeline aprovados e MobilityData 6.0.0 em seis datas,
  sem erros. Avisos temporais do histórico continuam preservados.
- Teste de importação e `tests/run_panel_analysis.R` também executados na cópia.
  Os 786 registros de pares e 96 registros de resumo coincidem com os CSVs
  anteriores, incluindo 693 pares utilizáveis.
- Feeds do diretório principal coincidem com as cópias da edição de 18/12;
  seus 84 checksums permaneceram válidos. `git diff --check` aprovado.
- Nenhum feed ou release principal foi regenerado; nenhum commit ou publicação.

## Pendências explicadas ao usuário

A pasta de validação acumula relatórios antigos e sua listagem completa pode
anexar arquivos de períodos que saíram da configuração. Além disso, logs e
relatórios contêm dados variáveis de execução; uma comparação byte a byte pode
recusar uma reconstrução mesmo com o mesmo GTFS. Código dessa parte não foi
alterado; itens mantidos no backlog.
