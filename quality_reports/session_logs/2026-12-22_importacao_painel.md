# Integração das coletas remotas

Foram incorporadas 14 rodadas de 17 a 22/12/2026 como extrações tabulares em
`data-raw/painel_extracoes/`. A transferência dos arquivos originais falhou por
DNS. A leitura tabular forneceu todos os registros disponíveis, com possível
normalização de datas e números. O relatório remoto de falha de 17/12 às 07h26
não contém observações.

O leitor passou a aceitar previsões relativas e horários locais, preservando
lacunas nos arquivos e excluindo-as do pareamento. Para previsões relativas,
o horário estimado é o relógio observado mais os minutos exibidos. O script
rejeita nomes repetidos entre as pastas local e de extrações.

A análise das 16 rodadas locais e extraídas produziu 693 pares utilizáveis,
23 não utilizáveis fora dos terminais e 70 envolvendo terminais. Os resultados
foram escritos em `output/panel_analysis/`.

Foram executados `Rscript tests/test_panel_import.R`,
`Rscript tests/run_panel_analysis.R`, `python3 tests/check_feed.py` e os testes
de auditoria, parada e cenários. A construção completa via `R/build_gtfs.R`
também terminou em uma cópia temporária isolada, preservando as alterações e os
releases existentes no projeto. A recuperação e comparação dos
bytes originais seguem pendentes.

## Recuperação dos originais

O Chrome local autenticado permitiu baixar os 14 CSVs. Os tamanhos conferem
com a Biblioteca e os registros coincidem com as extrações após normalização
de datas e números. Os originais substituíram as extrações na análise.
O manifesto em `data-raw/painel/remote_import_manifest.csv` contém SHA-256.

## Preparação para versionamento

O manifesto versionável mantém nomes, tamanhos e SHA-256. A versão com IDs
internos da Biblioteca foi preservada somente em `output/local/`, ignorada pelo
Git. Os bytes dos 14 CSVs originais e seus hashes não foram alterados.
