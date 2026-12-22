# Amostragem dos tempos entre estações

1. Consultar os painéis públicos da L1 em grupos pequenos, nos dois sentidos, em janelas de pico, entrepico e fim de semana. Verificar a disponibilidade da L2 separadamente.
2. Registrar o relógio do painel, estação, sentido, número exibido e horário previsto. Repetir em cinco dias úteis, sábado e domingo. Deduplicar por viagem e janela, verificando a estabilidade dos identificadores.
3. Parear previsões da mesma composição em estações adjacentes. Calcular diferenças em minutos, distâncias ao longo dos shapes e velocidades comerciais implícitas. Registrar lacunas e mudanças de previsão.
4. Resumir mediana e percentis por trecho, sentido e período. A resolução de um minuto limita a precisão. Manter o tempo de parada como hipótese explícita até haver observações independentes.
5. Avaliar a cobertura antes de alterar o GTFS. Recalibrar e validar o feed apenas com suporte suficiente.
