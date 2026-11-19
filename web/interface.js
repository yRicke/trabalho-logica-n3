'use strict';

const tiposPecas = [
  ['cpu', 'Processador'],
  ['placa_mae', 'Placa-mãe'],
  ['memoria', 'Memória RAM'],
  ['gpu', 'Placa de vídeo'],
  ['ssd', 'SSD'],
  ['fonte', 'Fonte'],
  ['gabinete', 'Gabinete'],
];

const exemploConflitos = [
  'nova_9600', 'base_b650', 'ram_16d4', 'flux_x9', 'nvme_1000', 'fonte_450', 'case_mini',
];
const porId = id => document.getElementById(id);
const filtros = porId('filtros');
const manual = porId('montagem-manual');
const diagnostico = porId('diagnostico');
const resumoBusca = porId('resumo-busca');
const estadoBusca = porId('estado-busca');
const erroMotor = porId('erro-motor');
const exemplo = porId('exemplo');
const abas = [porId('aba-busca'), porId('aba-manual')];
const campos = [filtros, manual].map(formulario => formulario.querySelector('fieldset'));
const reais = new Intl.NumberFormat('pt-BR', { style: 'currency', currency: 'BRL' });
const paginacao = porId('paginacao');
const anterior = porId('pagina-anterior');
const proxima = porId('proxima-pagina');
const porPagina = 4;
const catalogo = new Map();

let consultar;
let configuracoes = [];
let pagina = 0;
let ocupado = true;

function abrirAba(aba, focar = false) {
  for (const opcao of abas) {
    const ativa = opcao === aba;
    opcao.setAttribute('aria-selected', String(ativa));
    opcao.tabIndex = ativa ? 0 : -1;
    porId(opcao.getAttribute('aria-controls')).hidden = !ativa;
  }
  if (focar) aba.focus();
}

function montarCamposDoCatalogo() {
  const camposMontagem = porId('campos-montagem');
  for (const [tipo, rotulo] of tiposPecas) {
    const grupo = document.createElement('div');
    const seletor = document.createElement('select');
    seletor.id = `manual-${tipo}`;
    seletor.name = tipo;
    seletor.required = true;
    seletor.add(new Option('Selecione uma peça', ''));

    const label = document.createElement('label');
    label.textContent = rotulo;
    label.htmlFor = seletor.id;
    grupo.append(label, seletor);
    camposMontagem.append(grupo);
  }

  for (const [id, { tipo, nome }] of catalogo) {
    manual.elements[tipo].add(new Option(nome, id));
    const filtro = filtros.elements.namedItem(tipo);
    if (filtro) filtro.add(new Option(nome, id));
  }
}

function definirOcupado(valor) {
  ocupado = valor;
  for (const campo of campos) campo.disabled = ocupado;
  exemplo.disabled = ocupado;
}

async function executar(tarefa) {
  if (ocupado) return;
  erroMotor.hidden = true;
  definirOcupado(true);
  try {
    await tarefa();
  } catch (erro) {
    erroMotor.textContent = `O motor Prolog não pôde concluir a consulta. ${erro.message}`;
    erroMotor.hidden = false;
  } finally {
    definirOcupado(false);
  }
}

function preencherManual(pecas) {
  tiposPecas.forEach(([tipo], indice) => {
    manual.elements[tipo].value = pecas[indice];
  });
}

function criarCartao({ pecas, valor }) {
  const cartao = porId('modelo-configuracao').content.cloneNode(true);
  cartao.querySelector('.preco').textContent = reais.format(valor);
  const lista = cartao.querySelector('.pecas');
  tiposPecas.forEach(([, rotulo], indice) => {
    const linha = document.createElement('div');
    const chave = document.createElement('dt');
    const nome = document.createElement('dd');
    chave.textContent = rotulo;
    nome.textContent = catalogo.get(pecas[indice]).nome;
    linha.append(chave, nome);
    lista.append(linha);
  });
  cartao.querySelector('button').addEventListener('click', () => {
    if (ocupado) return;
    abrirAba(abas[1], true);
    preencherManual(pecas);
    manual.requestSubmit();
  });
  return cartao;
}

function renderizarPagina() {
  const inicio = pagina * porPagina;
  const itens = configuracoes.slice(inicio, inicio + porPagina);
  porId('lista-configuracoes').replaceChildren(...itens.map(criarCartao));
  const paginas = Math.ceil(configuracoes.length / porPagina);
  paginacao.hidden = paginas < 2;
  anterior.disabled = pagina === 0;
  proxima.disabled = pagina + 1 >= paginas;
  porId('pagina-atual').textContent = `Página ${pagina + 1} de ${paginas}`;
}

// Somente IDs do catálogo podem virar átomos na consulta.
function pecaProlog(tipo, id) {
  if (catalogo.get(id)?.tipo !== tipo || !/^[a-z][a-z0-9_]*$/.test(id)) {
    throw new Error('Selecione uma peça válida do catálogo.');
  }
  return id;
}

async function buscar() {
  resumoBusca.textContent = 'Consultando as regras de compatibilidade…';
  estadoBusca.hidden = true;
  configuracoes = [];
  pagina = 0;
  renderizarPagina();

  const { orcamento, ramMin, ssdMin, cpu, gpu } = filtros.elements;
  const limites = [orcamento.valueAsNumber, Number(ramMin.value), Number(ssdMin.value)];
  if (limites.some(valor => !Number.isSafeInteger(valor) || valor < 0)) {
    resumoBusca.textContent = 'Revise os valores dos filtros.';
    return;
  }

  try {
    const cpuProlog = cpu.value ? pecaProlog('cpu', cpu.value) : 'Cpu';
    const gpuProlog = gpu.value ? pecaProlog('gpu', gpu.value) : 'Gpu';
    const config = `config(${cpuProlog}, Placa, Ram, ${gpuProlog}, Ssd, Fonte, Gabinete)`;
    const regra = `gerar_configuracao(${limites.join(', ')}, ${config}, Total)`;
    // findall reúne as respostas produzidas pelo backtracking em uma lista Prolog.
    const resposta = await consultar(`findall(resultado(${config}, Total), ${regra}, Lista).`);
    configuracoes = listaProlog(resposta.lookup('Lista')).map(({ args: [montagem, total] }) => ({
      pecas: montagem.args.map(peca => peca.id),
      valor: total.value,
    }));
    configuracoes.sort((a, b) => a.valor - b.valor);
  } catch (erro) {
    resumoBusca.textContent = 'Busca interrompida.';
    throw erro;
  }

  if (configuracoes.length === 0) {
    resumoBusca.textContent = 'Nenhuma configuração encontrada';
    estadoBusca.textContent = 'Aumente o orçamento, reduza as capacidades mínimas ou libere a escolha de processador e placa de vídeo.';
    estadoBusca.hidden = false;
  } else {
    const contagem = configuracoes.length === 1 ? '1 combinação' : `${configuracoes.length} combinações`;
    resumoBusca.textContent = `${contagem} · menor preço primeiro`;
  }
  renderizarPagina();
}

function limparDiagnostico(texto = 'Envie as peças selecionadas para verificar a montagem.') {
  diagnostico.className = 'estado';
  diagnostico.textContent = texto;
}

async function verificarMontagem() {
  limparDiagnostico('Verificando a montagem…');
  try {
    const pecas = tiposPecas.map(([tipo]) => pecaProlog(tipo, manual.elements[tipo].value));
    const config = `config(${pecas.join(', ')})`;
    const resposta = await consultar(`
      preco_configuracao(${config}, Total),
      potencia_recomendada(${pecas[0]}, ${pecas[3]}, Watts),
      findall(Texto, (incompatibilidade(${config}, Motivo), mensagem(Motivo, Texto)), Motivos).
    `);
    const motivos = listaProlog(resposta.lookup('Motivos'));
    const preco = reais.format(resposta.lookup('Total').value);
    const watts = resposta.lookup('Watts').value;

    const titulo = document.createElement('h3');
    const descricao = document.createElement('p');
    diagnostico.replaceChildren(titulo);
    diagnostico.classList.add(motivos.length ? 'conflitos' : 'valida');
    titulo.textContent = motivos.length ? 'Montagem incompatível' : 'Montagem compatível';

    if (motivos.length) {
      const lista = document.createElement('ul');
      for (const motivo of motivos) {
        const item = document.createElement('li');
        item.textContent = motivo.id;
        lista.append(item);
      }
      diagnostico.append(lista);
    }
    descricao.textContent = `Preço estimado de ${preco}. Fonte recomendada a partir de ${watts} W.`;
    diagnostico.append(descricao);
  } catch (erro) {
    limparDiagnostico('Verificação interrompida.');
    throw erro;
  }
}

for (const aba of abas) {
  aba.addEventListener('click', () => abrirAba(aba));
  aba.addEventListener('keydown', evento => {
    if (!['ArrowLeft', 'ArrowRight', 'Home', 'End'].includes(evento.key)) return;
    evento.preventDefault();
    const destino = { Home: abas[0], End: abas.at(-1) }[evento.key] ?? abas.find(opcao => opcao !== aba);
    abrirAba(destino, true);
  });
}

for (const [botao, passo] of [[anterior, -1], [proxima, 1]]) {
  botao.addEventListener('click', () => {
    pagina += passo;
    renderizarPagina();
    porId('titulo-resultados').focus();
  });
}

filtros.addEventListener('submit', evento => {
  evento.preventDefault();
  void executar(buscar);
});

manual.addEventListener('input', () => limparDiagnostico());
manual.addEventListener('submit', evento => {
  evento.preventDefault();
  void executar(verificarMontagem);
});

exemplo.addEventListener('click', () => {
  preencherManual(exemploConflitos);
  manual.requestSubmit();
});

async function iniciar() {
  try {
    consultar = await abrirMotorProlog();
    const resposta = await consultar('findall(peca(Tipo, Id, Nome), componente(Tipo, Id, Nome, _), Pecas).');
    for (const { args: [tipo, id, nome] } of listaProlog(resposta.lookup('Pecas'))) {
      catalogo.set(id.id, { tipo: tipo.id, nome: nome.id });
    }
    montarCamposDoCatalogo();
  } catch (erro) {
    resumoBusca.textContent = 'Catálogo indisponível.';
    erroMotor.textContent = `Erro ao carregar o motor Prolog. ${erro.message}`;
    erroMotor.hidden = false;
    return;
  }
  definirOcupado(false);
  await executar(buscar);
}

void iniciar();
