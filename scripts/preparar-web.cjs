const { readFileSync, writeFileSync } = require('node:fs');
const { resolve } = require('node:path');

const raiz = resolve(__dirname, '..');
const prolog = readFileSync(resolve(raiz, 'montador.pl'), 'utf8').replace(/\r\n/g, '\n');
const script = '// Gerado por scripts/preparar-web.cjs a partir de montador.pl.\n' +
  `const CODIGO_PROLOG = ${JSON.stringify(prolog)};\n`;
const destino = resolve(raiz, 'web/base-prolog.js');

if (process.argv.includes('--verificar')) {
  if (readFileSync(destino, 'utf8').replace(/\r\n/g, '\n') !== script) {
    console.error('A base do navegador está desatualizada. Execute node scripts/preparar-web.cjs.');
    process.exitCode = 1;
  }
} else {
  writeFileSync(destino, script);
}
