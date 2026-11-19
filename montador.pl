% Encaixe — catálogo simulado e regras de compatibilidade do Tema 5.
% Preços em reais inteiros, capacidades em GB, dimensões em mm e potência em W.

% cpu(Id, Socket, Consumo, Preco).
cpu(atlas_4600, am4, 65, 590).
cpu(nova_7600, am5, 65, 1090).
cpu(nova_9600, am5, 105, 1590).

% placa_mae(Id, Socket, TipoRam, MaxRam, Formato, BiosInstalada, Preco).
placa_mae(base_a520, am4, ddr4, 32, matx, 120, 450).
placa_mae(prime_b550, am4, ddr4, 64, atx, 140, 690).
placa_mae(base_b650, am5, ddr5, 64, matx, 120, 850).
placa_mae(studio_b650, am5, ddr5, 96, atx, 140, 1150).

% memoria(Id, TipoRam, Capacidade, Preco).
memoria(ram_16d4, ddr4, 16, 240).
memoria(ram_32d4, ddr4, 32, 410).
memoria(ram_64d4, ddr4, 64, 720).
memoria(ram_16d5, ddr5, 16, 380).
memoria(ram_32d5, ddr5, 32, 590).
memoria(ram_64d5, ddr5, 64, 1050).

% gpu(Id, Comprimento, Consumo, Preco).
gpu(flux_s4, 240, 115, 1440).
gpu(flux_x7, 285, 245, 2190).
gpu(flux_x9, 330, 355, 3340).

% ssd(Id, Interface, Capacidade, Preco).
ssd(sata_480, sata, 480, 230).
ssd(nvme_500, nvme, 500, 290).
ssd(nvme_1000, nvme, 1000, 460).

% fonte(Id, PotenciaNominal, Preco).
fonte(fonte_450, 450, 240).
fonte(fonte_650, 650, 360).
fonte(fonte_750, 750, 490).

% gabinete(Id, FormatoMaximo, EspacoGpu, Preco).
gabinete(case_mini, matx, 260, 240).
gabinete(case_air, atx, 305, 360).
gabinete(case_tower, atx, 360, 530).

% Versões aceitas para cada combinação de placa-mãe e processador.
bios_minima(base_a520, atlas_4600, 100).
bios_minima(prime_b550, atlas_4600, 120).
bios_minima(base_b650, nova_7600, 100).
bios_minima(base_b650, nova_9600, 140).
bios_minima(studio_b650, nova_7600, 100).
bios_minima(studio_b650, nova_9600, 140).

% Cada fato representa uma etapa de atualização disponível para a placa.
atualizacao_bios(base_a520, 100, 120).
atualizacao_bios(prime_b550, 100, 120).
atualizacao_bios(prime_b550, 120, 140).
atualizacao_bios(base_b650, 100, 120).
atualizacao_bios(base_b650, 120, 140).
atualizacao_bios(studio_b650, 100, 120).
atualizacao_bios(studio_b650, 120, 140).

conexao_ssd(base_a520, sata).
conexao_ssd(prime_b550, sata).
conexao_ssd(prime_b550, nvme).
conexao_ssd(base_b650, sata).
conexao_ssd(base_b650, nvme).
conexao_ssd(studio_b650, sata).
conexao_ssd(studio_b650, nvme).

% formato_aceito(FormatoMaximoDoGabinete, FormatoDaPlaca).
formato_aceito(matx, matx).
formato_aceito(atx, matx).
formato_aceito(atx, atx).

nome(atlas_4600, 'Atlas 4600').
nome(nova_7600, 'Nova 7600').
nome(nova_9600, 'Nova 9600').
nome(base_a520, 'Base A520 mATX').
nome(prime_b550, 'Prime B550 ATX').
nome(base_b650, 'Base B650 mATX').
nome(studio_b650, 'Studio B650 ATX').
nome(ram_16d4, 'DDR4 16 GB').
nome(ram_32d4, 'DDR4 32 GB').
nome(ram_64d4, 'DDR4 64 GB').
nome(ram_16d5, 'DDR5 16 GB').
nome(ram_32d5, 'DDR5 32 GB').
nome(ram_64d5, 'DDR5 64 GB').
nome(flux_s4, 'Flux S4').
nome(flux_x7, 'Flux X7').
nome(flux_x9, 'Flux X9').
nome(sata_480, 'SATA 480 GB').
nome(nvme_500, 'NVMe 500 GB').
nome(nvme_1000, 'NVMe 1 TB').
nome(fonte_450, 'Volt 450 W').
nome(fonte_650, 'Volt 650 W').
nome(fonte_750, 'Volt 750 W').
nome(case_mini, 'Frame Mini').
nome(case_air, 'Frame Air').
nome(case_tower, 'Frame Tower').

mensagem(socket, 'O processador e a placa-mãe usam sockets diferentes.').
mensagem(bios, 'A BIOS instalada na placa-mãe não atende ao processador.').
mensagem(tipo_ram, 'A memória e a placa-mãe usam gerações de RAM diferentes.').
mensagem(limite_ram, 'A capacidade de RAM ultrapassa o limite da placa-mãe.').
mensagem(interface_ssd, 'A placa-mãe não oferece a conexão usada pelo SSD.').
mensagem(formato_placa, 'O gabinete não comporta o formato da placa-mãe.').
mensagem(tamanho_gpu, 'A placa de vídeo excede o comprimento disponível no gabinete.').
mensagem(potencia, 'A fonte está abaixo da potência recomendada para o conjunto.').

% Caso base: chegamos à versão de destino. O passo segue uma atualização
% direta e continua dali. Versões crescentes evitam ciclos na cadeia.
caminho_bios(_, Versao, Versao, [Versao]).
caminho_bios(Placa, Origem, Destino, [Origem|Restante]) :-
    atualizacao_bios(Placa, Origem, Proxima),
    Proxima > Origem,
    caminho_bios(Placa, Proxima, Destino, Restante).

% A BIOS instalada atende se ela for a mínima ou for alcançável a partir dela.
bios_atende(Cpu, Placa) :-
    bios_minima(Placa, Cpu, Minima),
    placa_mae(Placa, _, _, _, _, Instalada, _),
    caminho_bios(Placa, Minima, Instalada, _).

% Os atributos já estão ligados quando os operadores \= e \+ são usados.
conflito_cpu(Cpu, Placa, socket) :-
    cpu(Cpu, SocketCpu, _, _),
    placa_mae(Placa, SocketPlaca, _, _, _, _, _),
    SocketCpu \= SocketPlaca.
conflito_cpu(Cpu, Placa, bios) :-
    cpu(Cpu, Socket, _, _),
    placa_mae(Placa, Socket, _, _, _, _, _),
    \+ bios_atende(Cpu, Placa).

conflito_ram(Ram, Placa, tipo_ram) :-
    memoria(Ram, TipoRam, _, _),
    placa_mae(Placa, _, TipoPlaca, _, _, _, _),
    TipoRam \= TipoPlaca.
conflito_ram(Ram, Placa, limite_ram) :-
    memoria(Ram, _, Capacidade, _),
    placa_mae(Placa, _, _, Maximo, _, _, _),
    Capacidade > Maximo.

conflito_ssd(Ssd, Placa, interface_ssd) :-
    ssd(Ssd, Interface, _, _),
    placa_mae(Placa, _, _, _, _, _, _),
    \+ conexao_ssd(Placa, Interface).

conflito_gabinete(Placa, Gpu, Gabinete, formato_placa) :-
    placa_mae(Placa, _, _, _, Formato, _, _),
    gpu(Gpu, _, _, _),
    gabinete(Gabinete, FormatoMaximo, _, _),
    \+ formato_aceito(FormatoMaximo, Formato).
conflito_gabinete(Placa, Gpu, Gabinete, tamanho_gpu) :-
    placa_mae(Placa, _, _, _, _, _, _),
    gpu(Gpu, Comprimento, _, _),
    gabinete(Gabinete, _, Espaco, _),
    Comprimento > Espaco.

% Estimativa didática: CPU + GPU + 75 W para o restante, com 25% de margem.
% A divisão inteira com +99 arredonda para o próximo watt quando necessário.
potencia_recomendada(Cpu, Gpu, Potencia) :-
    cpu(Cpu, _, WattsCpu, _),
    gpu(Gpu, _, WattsGpu, _),
    Potencia is ((WattsCpu + WattsGpu + 75) * 125 + 99) // 100.

conflito_fonte(Cpu, Gpu, Fonte, potencia) :-
    potencia_recomendada(Cpu, Gpu, Recomendada),
    fonte(Fonte, Nominal, _),
    Nominal < Recomendada.

% Diagnóstico: com as sete peças definidas, devolve um motivo por resposta.
incompatibilidade(config(Cpu, Placa, _, _, _, _, _), Motivo) :-
    conflito_cpu(Cpu, Placa, Motivo).
incompatibilidade(config(_, Placa, Ram, _, _, _, _), Motivo) :-
    conflito_ram(Ram, Placa, Motivo).
incompatibilidade(config(_, Placa, _, _, Ssd, _, _), Motivo) :-
    conflito_ssd(Ssd, Placa, Motivo).
incompatibilidade(config(_, Placa, _, Gpu, _, _, Gabinete), Motivo) :-
    conflito_gabinete(Placa, Gpu, Gabinete, Motivo).
incompatibilidade(config(Cpu, _, _, Gpu, _, Fonte, _), Motivo) :-
    conflito_fonte(Cpu, Gpu, Fonte, Motivo).

preco_configuracao(config(Cpu, Placa, Ram, Gpu, Ssd, Fonte, Gabinete), Total) :-
    cpu(Cpu, _, _, PCpu),
    placa_mae(Placa, _, _, _, _, _, PPlaca),
    memoria(Ram, _, _, PRam),
    gpu(Gpu, _, _, PGpu),
    ssd(Ssd, _, _, PSsd),
    fonte(Fonte, _, PFonte),
    gabinete(Gabinete, _, _, PGabinete),
    Total is PCpu + PPlaca + PRam + PGpu + PSsd + PFonte + PGabinete.

% Mantendo alguma peça livre, Prolog tenta fatos alternativos por backtracking.
% Cada restrição é aplicada assim que as peças de que ela depende são escolhidas.
gerar_configuracao(Orcamento, RamMin, SsdMin, Config, Total) :-
    Config = config(Cpu, Placa, Ram, Gpu, Ssd, Fonte, Gabinete),
    cpu(Cpu, _, _, _),
    placa_mae(Placa, _, _, _, _, _, _),
    \+ conflito_cpu(Cpu, Placa, _),
    memoria(Ram, _, RamGB, _),
    RamGB >= RamMin,
    \+ conflito_ram(Ram, Placa, _),
    ssd(Ssd, _, SsdGB, _),
    SsdGB >= SsdMin,
    \+ conflito_ssd(Ssd, Placa, _),
    gpu(Gpu, _, _, _),
    fonte(Fonte, _, _),
    \+ conflito_fonte(Cpu, Gpu, Fonte, _),
    gabinete(Gabinete, _, _, _),
    \+ conflito_gabinete(Placa, Gpu, Gabinete, _),
    preco_configuracao(Config, Total),
    Total =< Orcamento.

% A interface enumera as peças pelo mesmo catálogo usado nas regras.
item(cpu, Id, Preco) :- cpu(Id, _, _, Preco).
item(placa_mae, Id, Preco) :- placa_mae(Id, _, _, _, _, _, Preco).
item(memoria, Id, Preco) :- memoria(Id, _, _, Preco).
item(gpu, Id, Preco) :- gpu(Id, _, _, Preco).
item(ssd, Id, Preco) :- ssd(Id, _, _, Preco).
item(fonte, Id, Preco) :- fonte(Id, _, Preco).
item(gabinete, Id, Preco) :- gabinete(Id, _, _, Preco).

componente(Tipo, Id, Nome, Preco) :-
    item(Tipo, Id, Preco),
    nome(Id, Nome).
