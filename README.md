# Encaixe | Montador de PC em Prolog

**Henrique Vieira** (`yRicke`) · Engenharia de Software, 3º período, UniRV — campus Rio Verde

Lógica Aplicada à Computação · Atividade 28 (N3) · Tema 5

Comprar peças separadas exige conferir se elas cabem no gabinete, se a placa-mãe aceita o processador, a RAM e o SSD, e se a fonte comporta o consumo do conjunto. O Encaixe gera montagens que atendem a essas regras e a um orçamento. Também explica os conflitos de uma montagem escolhida manualmente.

O catálogo usa 25 peças e preços simulados. O modelo prevê uma GPU dedicada, usa versões de BIOS fictícias para cada placa e estima a fonte com 75 W adicionais para os demais componentes e 25% de margem. Cada montagem soma as sete peças do catálogo. Conectores de alimentação, refrigeração e frete estão fora do modelo.

## Como executar

1. Abra [`index.html`](index.html) no navegador, com os demais arquivos nas pastas originais. A interface funciona offline.
2. Em **Buscar configurações**, escolha orçamento, RAM e SSD mínimos. Selecione um processador ou uma GPU quando quiser restringir a busca a uma peça. O resultado lista as montagens do menor para o maior preço.
3. Em **Verificar peças**, monte um PC e veja os conflitos, o preço e a potência recomendada. **Exemplo com conflitos** já preenche e verifica uma montagem com erros. Em qualquer resultado da busca, **Verificar esta montagem** abre as peças correspondentes no diagnóstico.

Para experimentar os predicados no terminal, instale o SWI-Prolog e rode o comando abaixo na raiz do projeto. [Download do SWI-Prolog](https://www.swi-prolog.org/Download.html)

```powershell
swipl -s montador.pl
```

No prompt `?-`, digite uma consulta terminada em ponto. Pressione `;` quando quiser pedir a próxima resposta. O comando abaixo roda os testes e encerra o interpretador.

```powershell
swipl -q -s testes/montador_tests.pl -g run_tests -t halt
```

## O mínimo para entender o código

1. **Fatos.** `cpu(atlas_4600, am4, 65, 590).` registra o ID, socket, consumo e preço de um processador. `cpu/4` indica que o predicado `cpu` tem quatro argumentos. IDs e valores fixos como `am4` são átomos. Nomes iniciados com maiúscula, como `Socket`, são variáveis. `_` ignora um valor.
2. **Unificação.** Ao consultar `cpu(atlas_4600, Socket, _, _)`, o Prolog consegue ligar `Socket` a `am4`. O vínculo pode ser usado na próxima condição. Em `conflito_cpu/3`, compartilhar `Socket` entre CPU e placa-mãe confirma que os dois sockets coincidem antes de testar a BIOS.
3. **Regras e restrições.** `Cabeça :- Condição1, Condição2.` significa que a cabeça é verdadeira quando ambas as condições forem satisfeitas. `\=` testa se dois termos não podem ser unificados. `\+` tem sucesso quando o objetivo interno falha. Em `\+ conflito_cpu(Cpu, Placa, _)`, as peças já foram ligadas ao catálogo e `_` permite procurar qualquer motivo de conflito.
4. **Recursão.** `caminho_bios/4` encerra quando a versão em que se encontra é a versão de destino. Caso contrário, consulta a próxima versão em `atualizacao_bios/3` e repete a busca a partir dela. `bios_atende/2` tenta ir da versão mínima até a instalada. Em uma cadeia como `100 → 120 → 140`, a lista de resposta registra cada etapa. O teste de versão crescente impede ciclos.
5. **Backtracking.** `gerar_configuracao/5` escolhe peças da base e testa as restrições ao longo da montagem. Quando um teste falha ou quando você pede outra resposta, o Prolog retorna à última escolha que ainda tem alternativas. Na consulta 2 abaixo, somente a fonte fica livre, então o Prolog tenta as três opções cadastradas.

### Onde ler no projeto

| Arquivo | O que contém |
| --- | --- |
| [`montador.pl`](montador.pl) | 81 fatos, incluindo os 25 componentes. Também contém `caminho_bios/4`, as regras `conflito_*`, `incompatibilidade/2` para diagnosticar e `gerar_configuracao/5` para buscar montagens. |
| [`index.html`](index.html) e [`web/estilos.css`](web/estilos.css) | Estrutura e aparência dos formulários, resultados e diagnóstico. |
| [`web/interface.js`](web/interface.js) e [`web/prolog.js`](web/prolog.js) | O JavaScript monta a consulta, chama o Tau Prolog, recebe a lista produzida por `findall/3`, ordena por preço e atualiza a interface. |

Edite os fatos e regras em `montador.pl`. Após alterar esse arquivo, execute `node scripts/preparar-web.cjs` na raiz para atualizar a cópia que o navegador carrega offline. `node scripts/preparar-web.cjs --verificar` confirma que os arquivos estão em sincronia. O Node.js é necessário para essa atualização. O interpretador local é o [Tau Prolog 0.3.4](https://github.com/tau-prolog/tau-prolog), distribuído com sua [licença BSD de três cláusulas](web/vendor/TAU-PROLOG-LICENSE.txt).

## Consultas com resultados esperados

### 1. Consultar os dados de uma peça

```prolog
componente(placa_mae, base_a520, Nome, Preco).
```

Esperado `Nome = 'Base A520 mATX', Preco = 450`. A consulta combina o nome e o preço pelo mesmo ID.

### 2. Gerar várias montagens por backtracking

```prolog
gerar_configuracao(3680, 16, 480,
    config(atlas_4600, base_a520, ram_16d4, flux_s4, sata_480, Fonte, case_mini),
    Total).
```

O SWI-Prolog devolve três respostas. Use `;` para avançar entre elas.

| `Fonte` | `Total` |
| --- | ---: |
| `fonte_450` | 3430 |
| `fonte_650` | 3550 |
| `fonte_750` | 3680 |

O total de R$ 3.680 passa porque o orçamento é inclusivo (`=<`).

### 3. Percorrer a cadeia de BIOS

```prolog
caminho_bios(studio_b650, 100, 140, Caminho).
```

Esperado `Caminho = [100, 120, 140]`. Há dois passos recursivos antes de alcançar o caso base na versão 140.

### 4. Identificar sockets diferentes com `\=`

```prolog
conflito_cpu(atlas_4600, base_b650, Motivo).
```

Esperado `Motivo = socket`. O teste `am4 \= am5` tem sucesso.

### 5. Identificar BIOS insuficiente com `\+`

```prolog
conflito_cpu(nova_9600, base_b650, Motivo).
```

Esperado `Motivo = bios`. Os sockets coincidem, mas a BIOS mínima (140) não alcança a instalada (120) pela cadeia de atualizações. `bios_atende/2` falha e sua negação tem sucesso.

### 6. Listar todos os conflitos de uma montagem

```prolog
findall(Motivo, incompatibilidade(
    config(nova_9600, base_b650, ram_16d4, flux_x9, nvme_1000, fonte_450, case_mini),
    Motivo), Motivos).
```

Esperado `Motivos = [bios, tipo_ram, tamanho_gpu, potencia]`. Essa é a mesma montagem do botão **Exemplo com conflitos**. A fonte recomendada é de 669 W e a GPU de 330 mm excede o limite de 260 mm do Frame Mini.

### 7. Confirmar uma falha esperada por orçamento

```prolog
gerar_configuracao(3429, 16, 480, _, _).
```

Esperado `false.`. A montagem mais barata custa R$ 3.430.

## Roteiro de defesa (cerca de 6 minutos)

| Tempo | Demonstração |
| --- | --- |
| 0:00–1:00 | Explique o problema e leia um fato `cpu/4`, identificando o significado de cada argumento. |
| 1:00–2:30 | Busque no navegador por montagens com orçamento de R$ 3.680 e explique que o Prolog tenta peças alternativas. Mostre uma montagem encontrada. |
| 2:30–3:30 | Carregue **Exemplo com conflitos**. Aponte o conflito de RAM como exemplo de `\=` e o de BIOS como exemplo de `\+`. |
| 3:30–4:30 | Execute a consulta 3. Explique a regra de parada e acompanhe os passos `100 → 120 → 140`. |
| 4:30–6:00 | Execute a consulta 2, use `;` para percorrer as fontes e refaça com orçamento `3679`. A última resposta some. Execute a consulta 7 para mostrar `false.`. |

Para praticar o ajuste ao vivo, troque `ram_16d4` por `ram_16d5` na consulta 6 e preveja a nova lista antes de executar. O resultado esperado passa a ser `[bios, tamanho_gpu, potencia]` porque a placa `base_b650` usa DDR5.

<details>
<summary>Ilustração da interface</summary>

Imagem criada com o ImageGen e salva em [`web/pc.webp`](web/pc.webp).

> Wide landscape 3:2 product photograph for the right half of a clean Brazilian PC compatibility dashboard header. Centered premium black mid-tower desktop PC case, 3/4 view, genuine tempered glass window clearly showing a motherboard, horizontally mounted graphics card, two tidy blue-led fans on the front panel and small blue-lit CPU cooler. Keep the complete PC silhouette inside the central 70 percent of canvas height, generous space around the case. Deep midnight navy seamless studio background and floor, exact overall color range #08152c to #102742, controlled electric blue accent lighting and a subtle floor reflection, physical materials, commercial hardware catalog quality, no people, no brand marks, no text or captions, no icons, no watermark, no typography.

</details>
