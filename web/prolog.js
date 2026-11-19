'use strict';

// O JavaScript monta consultas; as regras e os cálculos são executados pelo Tau Prolog.
function executarEtapaProlog(executar) {
  return new Promise((resolver, rejeitar) => {
    executar({
      success: resolver,
      fail: () => rejeitar(new Error('A consulta não retornou o resultado esperado.')),
      error: erro => rejeitar(new Error(pl.format_answer(erro))),
      limit: () => rejeitar(new Error('A consulta excedeu o limite de inferências.')),
    });
  });
}

async function abrirMotorProlog() {
  const sessao = pl.create(2_000_000);
  await executarEtapaProlog(callbacks => sessao.consult(CODIGO_PROLOG, callbacks));

  return async consulta => {
    await executarEtapaProlog(callbacks => sessao.query(consulta, callbacks));
    return executarEtapaProlog(callbacks => sessao.answer(callbacks));
  };
}

// Tau Prolog representa [A, B] como encadeamento de pares com functor '.'.
function listaProlog(termo) {
  const itens = [];
  while (termo.id === '.') {
    const [primeiro, restante] = termo.args;
    itens.push(primeiro);
    termo = restante;
  }
  return itens;
}
