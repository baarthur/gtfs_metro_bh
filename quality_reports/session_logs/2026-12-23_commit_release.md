# Commit da última edição e texto de release — 23/12/2026

Usuário autorizou commit e push da última versão e pediu ajuda com a mensagem de
release. Aplicado procedimento `commit`; criação de tag/publicação de release
não faz parte desta autorização.

A exclusão de HTML no Git exigiu adequar os snapshots novos, para não publicar um
manifesto/checksums que referencie arquivos ausentes. A edição selecionada é
`2026.12.23.4`: JSONs/logs da validação e fontes efetivas, sem HTML e sem o antigo
experimento `R/write_feed_2025.R`. A URI local do input registrada pelo validador
foi convertida para URI relativa ao projeto; os achados foram conferidos idênticos.
Bibliotecas auxiliares de preview Quarto ficam ignoradas junto aos HTMLs.

Verificação: build completo, testes existentes e históricos (731 dias, 38 casos),
48 validações MobilityData sem erros e com avisos temporais documentados;
241 checksums válidos e nenhum arquivo da edição selecionada ignorado pelo Git.
Verificadas fontes/relatórios para caminhos pessoais e padrões de credenciais.

Escopo selecionado: código da reconstrução e empacotamento, regras de serviço,
evidências, testes, documentação, quatro ZIPs e somente a última edição.
Alterações preexistentes em `R/geometry.R`, ZIP/GPKG legados, o script experimental
e os snapshots intermediários permanecem locais, fora deste commit.

Mensagem sugerida em `quality_reports/releases/2026.12.23.4.md`: produtos por
período, novidade histórica, validação e hipóteses essenciais. Nenhuma release
publicada automaticamente.
