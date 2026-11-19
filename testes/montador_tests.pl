:- begin_tests(montador).
:- ensure_loaded('../montador.pl').

test(catalogo, true(Precos == [450])) :-
    findall(Preco, componente(placa_mae, base_a520, 'Base A520 mATX', Preco), Precos).

test(backtracking_e_orcamento_inclusivo,
     true(Opcoes == [fonte_450-3430, fonte_650-3550, fonte_750-3680])) :-
    Config = config(atlas_4600, base_a520, ram_16d4, flux_s4, sata_480, Fonte, case_mini),
    findall(Fonte-Total, gerar_configuracao(3680, 16, 480, Config, Total), Opcoes).

test(bios_em_duas_etapas, true(Caminhos == [[100, 120, 140]])) :-
    findall(Caminho, caminho_bios(studio_b650, 100, 140, Caminho), Caminhos).

test(bios_instalada_igual_a_minima, true(Caminhos == [[140]])) :-
    findall(Caminho, caminho_bios(studio_b650, 140, 140, Caminho), Caminhos).

test(restricao_socket, true(Motivos == [socket])) :-
    findall(Motivo, conflito_cpu(atlas_4600, base_b650, Motivo), Motivos).

test(restricao_bios, true(Motivos == [bios])) :-
    findall(Motivo, conflito_cpu(nova_9600, base_b650, Motivo), Motivos).

test(diagnostico_de_varios_conflitos,
     true(Motivos == [bios, tipo_ram, tamanho_gpu, potencia])) :-
    Config = config(nova_9600, base_b650, ram_16d4, flux_x9, nvme_1000, fonte_450, case_mini),
    findall(Motivo, incompatibilidade(Config, Motivo), Motivos).

test(limite_de_ram, true(Motivos == [limite_ram])) :-
    findall(Motivo, conflito_ram(ram_64d4, base_a520, Motivo), Motivos).

test(interface_ssd, true(Motivos == [interface_ssd])) :-
    findall(Motivo, conflito_ssd(nvme_500, base_a520, Motivo), Motivos).

test(formato_do_gabinete, true(Motivos == [formato_placa])) :-
    findall(Motivo, conflito_gabinete(prime_b550, flux_s4, case_mini, Motivo), Motivos).

test(arredondamento_da_potencia, true(Potencias == [669])) :-
    findall(Watts, potencia_recomendada(nova_9600, flux_x9, Watts), Potencias).

test(orcamento_insuficiente, [fail]) :-
    gerar_configuracao(3429, 16, 480, _, _).

test(gerador_respeita_o_diagnostico) :-
    forall(gerar_configuracao(1000000, 16, 480, Config, _),
           \+ incompatibilidade(Config, _)).

:- end_tests(montador).
