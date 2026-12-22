# Teste inicial do painel de Santa Efigênia

Em 17/12/2026, consultamos o painel público em um navegador durante a operação. A transcrição manual está em `tests/fixtures/painel_piloto_20261217.csv`. Os horários de observação vêm do relógio exibido no painel, em horário local. A última captura inclui apenas a direção Novo Eldorado–Vilarinho.

O painel exibiu três números de composição e previsões em minutos e horário por direção, além de marcadores em um diagrama linear de estações. Entre 05:49:36 e 05:49:57, a composição 0040 deixou a lista de previsões no sentido Vilarinho, e a 0048 apareceu. A previsão da 0046 mudou de 06:18 para 06:17 e voltou a 06:18 às 05:50:08. São previsões arredondadas ao minuto.

## Limitações

- Não identificamos coordenadas geográficas, timestamps de medição ou a frequência de atualização da fonte. O relógio do painel pode avançar independentemente dos dados.
- A posição gráfica é esquemática. Sem conhecer a regra de desenho, ela não fornece uma distância física confiável.
- A saída de uma composição da lista não comprova sua chegada ou partida no instante observado. O painel não permite medir diretamente o tempo de parada.
- Os números exibidos podem ajudar na associação entre observações. Sua estabilidade como identificadores ainda precisa ser verificada.
- Não houve coleta automatizada nem confirmação de autorização para uso contínuo.

## Próxima etapa

Confirmar com o operador a disponibilidade de dados e as condições de acesso. Se houver autorização, testar uma amostra limitada, avaliar a resolução e a estabilidade das previsões e procurar eventos de chegada e partida. Só então avaliar calibração de tempos e geração experimental de GTFS-RT.
