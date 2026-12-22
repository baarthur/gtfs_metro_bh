# Coleta dos painéis públicos

Os links em `data-raw/painel/stations.csv` vêm da página [Vá de Metrô](https://www.metrobh.com.br/va-de-metro/). Cada rodada registra os horários exibidos, o número da composição e a direção. A coleta usa a interface pública em um navegador, com uma visita por estação por rodada. Não há consulta direta a endpoints internos.

## Procedimento para o agente que coleta

1. Confira a data local em `America/Sao_Paulo`. Consulte cada link da coluna `panel_url` na ordem do arquivo, usando uma única aba. Aguarde o texto `N°` aparecer. Se não carregar, registre a falha e continue. Não insista em páginas bloqueadas.
2. Na árvore de acessibilidade ou no DOM visível, leia o nome da estação, o relógio, a direção e cada par número/horário sob “Trens chegando em”. A direção `De Novo Eldorado para Vilarinho` corresponde a `NEL_VRO`. A direção inversa corresponde a `VRO_NEL`.
3. Salve as linhas em `data-raw/painel/round_YYYYMMDD_HHMM.csv`, seguindo o cabeçalho `station,observed_at,direction,train_number,eta_displayed`. Use o código da estação no manifesto. Preserve zeros à esquerda do número. Inclua a data local no horário observado e registre o relógio de cada painel. Não invente linhas ausentes.
4. Rode `source("tests/run_panel_analysis.R")` no R. Registre a cobertura e falhas no relatório. As previsões são arredondadas ao minuto. Pares com mais de 30 segundos entre consultas são descartados, assim como pares de terminais e diferenças inválidas.

Para coletar por meio do navegador do agente, a seguinte função usa somente o conteúdo visível. Obtenha `links` da página oficial ou do manifesto, na ordem das estações. `panel` é uma aba do navegador já criada. Informe `date` no formato `YYYY-MM-DD` com a data local da rodada. Imprima o CSV retornado e grave-o no projeto.

```js
let collect = async (panel, links, date) => {
  let rows = ["station,observed_at,direction,train_number,eta_displayed"];
  let failures = [];
  for (let link of links) {
    try {
      await panel.goto(link.url);
      await panel.playwright.getByText(/N°/).first().waitFor({state:"visible", timeout:8000});
      let lines = (await panel.playwright.domSnapshot()).split("\n");
      let clock = lines.find(x => /heading "\d\d:\d\d:\d\d"/.test(x))?.match(/\d\d:\d\d:\d\d/)?.[0];
      if (!clock) throw Error("Relógio ausente");
      let direction = "";
      for (let i = 0; i < lines.length; i++) {
        if (lines[i].includes("De Novo Eldorado para Vilarinho")) direction = "NEL_VRO";
        if (lines[i].includes("De Vilarinho para Novo Eldorado")) direction = "VRO_NEL";
        let train = lines[i].match(/N°\s*(\d+)/)?.[1];
        let eta = lines[i+2]?.match(/(\d\d:\d\d)/)?.[1];
        if (train && eta && direction) rows.push([link.station, date+" "+clock, direction, train, eta].join(","));
      }
    } catch (error) { failures.push(link.station); }
  }
  return {csv: rows.join("\n"), failures};
};
```

O manifesto contém `panel_url`, que deve ser passado como `url` na função. Uma rodada sequencial leva alguns minutos. Mantenha as lacunas, evite novas tentativas imediatas e registre o horário efetivo. As janelas são dias úteis 06h30–07h30, 12h–13h e 17h–18h, sábados e domingos 09h–10h e 15h–16h.

## Interpretação

O pareamento usa número e sentido dentro da rodada. Um número pode reaparecer em outra viagem. Os valores são diferenças entre previsões de chegada e incluem a parada na origem. A identidade da composição e a estabilidade das previsões exigem verificação. O tempo de parada de 30 segundos é uma hipótese independente. A L2 exige uma fonte própria se não houver painéis públicos correspondentes.

## Execução agendada e recuperação

A rodada pode ser executada no Codex local com acesso ao repositório e ao navegador.
As automações agendadas também recebem o manifesto público no próprio prompt.
Quando o repositório estiver indisponível, a automação deve salvar o CSV na
Biblioteca do ChatGPT e fornecer seu link. Para importar, copie o CSV sem alterar
seus valores para `data-raw/painel/` e execute
`Rscript tests/run_panel_analysis.R` na raiz do projeto. Confira o nome e a data
para evitar duplicatas. O acesso ao navegador no ambiente remoto precisa ser
verificado em cada rodada.

### Importação de 17 a 22/12/2026

Os 14 CSVs originais foram baixados pelo Chrome local e copiados sem alteração
para `data-raw/painel/`. O arquivo `remote_import_manifest.csv` registra a
nome, tamanho e SHA-256 de cada arquivo. A correspondência com os IDs internos
da Biblioteca fica somente em `output/local/remote_import_manifest.private.csv`,
fora do Git. A comparação
das extrações tabulares anteriores com os originais coincidiu após normalizar
datas e números de composição.

O leitor aceita horários `HH:MM` e previsões relativas em minutos. Os timestamps
de observação podem ser locais sem fuso, com offset `-03:00`, ou UTC com sufixo
`Z`; os instantes são convertidos para `America/Sao_Paulo`. Formatos de fuso
não suportados são rejeitados, sem descartar o sufixo silenciosamente. Para previsões relativas, soma os minutos
ao horário observado de cada painel. Essa conversão introduz diferenças de
segundos entre consultas e mantém a incerteza do arredondamento. Números de
composição são preenchidos com zeros até quatro dígitos, conforme o padrão
local. Linhas sem número ou previsão permanecem nos originais e são excluídas
do pareamento.

A análise obtém as distâncias do feed principal `output/metro_bh.zip`, usando a
viagem `current_L1_0_weekday`. Ela interrompe com mensagem explícita se essa
referência estiver ausente; o ZIP legado `metro_bh_current.zip` não é necessário.
