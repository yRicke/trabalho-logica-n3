# Roteiro de gravação e entrega | Encaixe

**Tema 5 · Montador de PC em Prolog · Henrique Vieira**

## Antes de gravar

Abra `index.html` no navegador. No editor, deixe abertos `montador.pl`, `web/interface.js`, `web/prolog.js` e o README. Deixe o SWI-Prolog aberto com `swipl -s montador.pl`, executado na raiz do projeto. Copie cada consulta a partir do README e cole no prompt `?-`, incluindo o ponto final. [Bateria de consultas](README.md#consultas-com-resultados-esperados) · [Download do SWI-Prolog](https://www.swi-prolog.org/Download.html)

Faça um teste curto para conferir se o áudio está claro e se é possível ler o código e o terminal no vídeo.

## Sequência sugerida (cerca de 7 minutos)

### 0:00–0:45 · Tema e problema real

Mostre a tela inicial. Explique que montar um PC exige escolher peças que funcionem juntas, caibam no gabinete e respeitem o orçamento. Diga que o Encaixe gera combinações e diagnostica montagens manuais com um catálogo simulado.

### 0:45–2:30 · Implementação em `montador.pl`

1. Mostre `cpu(atlas_4600, am4, 65, 590).` e aponte o ID, o socket, o consumo em watts e o preço em reais. Mostre um fato de `placa_mae/7` e indique que a BIOS instalada faz parte desse registro.
2. Mostre `gerar_configuracao/5`. A regra escolhe peças do catálogo, chama as regras de conflito, soma os preços e compara o total com o orçamento usando `=<`. Explique como `gerar_configuracao/5` chama `conflito_cpu/3`, que consulta `bios_atende/2`, que usa `caminho_bios/4`.
3. Em `conflito_cpu/3`, aponte `SocketCpu \= SocketPlaca`. Os dois valores já foram obtidos dos fatos. Na cláusula de BIOS, a mesma variável `Socket` nos dois fatos exige sockets iguais. Em seguida, `\+ bios_atende(Cpu, Placa)` tem sucesso se a busca por uma BIOS compatível falhar.
4. Mostre as duas cláusulas de `caminho_bios/4`. Na primeira, origem e destino se unificam e a lista contém a última versão. Na segunda, `atualizacao_bios/3` fornece a próxima versão, o teste de crescimento garante o avanço e a regra chama a si mesma para montar o restante da lista.

### 2:30–5:30 · Execute as sete consultas no SWI-Prolog

Use as consultas completas do [README](README.md#consultas-com-resultados-esperados), na ordem abaixo. Mostre cada saída ao explicar o que ela prova.

| Consulta | O que mostrar no terminal |
| --- | --- |
| 1 · Catálogo | `Nome = 'Base A520 mATX'` e `Preco = 450`. O mesmo ID liga os dados da placa-mãe ao nome. |
| 2 · Backtracking | A variável `Fonte` fica livre. Pressione `;` entre as respostas e mostre `fonte_450` por R$ 3.430, `fonte_650` por R$ 3.550 e `fonte_750` por R$ 3.680. O último total é igual ao teto, então também passa. |
| 3 · Recursão | `Caminho = [100, 120, 140]`. A regra segue duas atualizações e chega ao caso base em `140`. |
| 4 · Restrição de socket | `Motivo = socket`. Os átomos `am4` e `am5` não se unificam. |
| 5 · Restrição de BIOS | `Motivo = bios`. Para esse par, a mínima é `140` e a instalada é `120`. A cadeia de versões crescentes não vai de `140` a `120`. |
| 6 · Diagnóstico | `Motivos = [bios, tipo_ram, tamanho_gpu, potencia]`. `findall/3` reúne todos os motivos encontrados. |
| 7 · Falha esperada | `false.`. O teto de R$ 3.429 fica abaixo do preço da montagem mais barata, de R$ 3.430. |

### 5:30–7:00 · Demonstração e integração Web

1. Em **Buscar configurações**, digite `3680` no orçamento e deixe os outros filtros no padrão. Clique em **Buscar montagens**, mostre as seis combinações e abra a mais barata em **Verificar esta montagem**. A tela mostra **Montagem compatível**.
2. Em **Verificar peças**, clique em **Exemplo com conflitos**. Relacione os quatro avisos ao resultado da consulta 6. Se quiser demonstrar uma correção, troque a memória para **DDR5 16 GB** e verifique de novo. O aviso de RAM desaparece.
3. No editor, mostre `buscar()` em `web/interface.js`. A função lê os filtros, monta a consulta com `gerar_configuracao/5` e usa `findall/3` para reunir as respostas. Mostre `abrirMotorProlog()` em `web/prolog.js`, onde o Tau Prolog carrega a base e executa as consultas. O JavaScript exibe os resultados e o Prolog decide a compatibilidade.

## Publicação e entrega

- [ ] Anexei `Encaixe-Tema-5.zip` ou usei o formato de anexos exigido pela atividade. O pacote contém `montador.pl`, `index.html`, a pasta `web/` e o `README.md`.
- [ ] Publiquei o vídeo no YouTube com visibilidade **Não listado**. [Ajuda do YouTube sobre o envio de vídeos](https://support.google.com/youtube/answer/57407?hl=pt-BR)
- [ ] Abri o link em uma janela anônima e confirmei que o vídeo reproduz com áudio. Quem tiver o link pode assistir. [Ajuda do YouTube sobre privacidade](https://support.google.com/youtube/answer/157177?hl=pt-BR)
- [ ] Colei o link do vídeo no campo de entrega e conferi o prazo exibido na atividade.

**Título sugerido no YouTube**

Encaixe | Montador de PC em Prolog | Tema 5

**Texto para colar na entrega após anexar o ZIP**

> Atividade 28 (N3) · Tema 5 — Compatibilidade de hardware com Prolog
>
> Henrique Vieira
>
> Código-fonte, interface Web e documentação no anexo Encaixe-Tema-5.zip.
>
> Vídeo não listado no YouTube — [cole aqui o link]

O repositório do projeto é privado. Use o ZIP para que o código possa ser corrigido sem depender de acesso ao GitHub. [Repositório](https://github.com/yRicke/trabalho-logica-n3)
