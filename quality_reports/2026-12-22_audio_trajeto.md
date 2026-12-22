# Gravação Central–Nova Suíça

A gravação fornecida tem aproximadamente 11min22s. A transcrição local com
Whisper.cpp, modelo multilíngue small quantizado, apresentou erros frequentes
em ruído de trem. A versão filtrada e trechos da versão original permitiram
reconhecer três nomes de estação. Os tempos abaixo são posições aproximadas
dos anúncios na versão filtrada, sujeitos a erro de segmentação.

| Estação anunciada | Posição aproximada |
|---|---:|
| Carlos Prates | 05:43 |
| Calafate | 07:13 |
| Nova Suíça | 10:05 |

Os intervalos entre os inícios estimados dos anúncios são cerca de 90 s e
172 s. O usuário observou que os anúncios precedem a frenagem e a chegada,
com antecedência variável. Esses intervalos não identificam tempos de viagem.
Não foi possível identificar com confiança os anúncios de Central e Lagoinha
nem marcar abertura e fechamento de portas.

## Comparação com as previsões dos painéis

| Trecho | Mediana dos painéis | Pares |
|---|---:|---:|
| Central → Lagoinha | 3 min | 18 |
| Lagoinha → Carlos Prates | 3 min | 15 |
| Carlos Prates → Calafate | 3 min | 19 |
| Calafate → Nova Suíça | 2 min | 20 |

Os valores vêm de `output/panel_analysis/pairs.csv`, filtrados por pares
utilizáveis e sentido. Os painéis têm resolução de um minuto. O áudio contém
uma única viagem e os intervalos de anúncio não são diretamente comparáveis
às diferenças de previsões de chegada.

## Próximo passo

Se houver referência observada às portas ou à parada, marcar manualmente
esses eventos no áudio e estimar chegada–chegada e parada separadamente.
A energia por faixa de frequência foi examinada, mas não permitiu identificar
esses eventos com segurança. Manter as velocidades e a hipótese de parada
de 30 s até obter evidência adicional.
