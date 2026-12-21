// Exporta os exemplos do catálogo de blocos (HTML) para JSON.
// Uso: node ferramentas/exportar_catalogo.js <pasta catalogo/codigo> <saida.json>
// Lê data.js, data2.js e pagesdata.js sem rodar o resto do catálogo.
const fs = require('fs');
const path = require('path');
const [pasta, saida] = process.argv.slice(2);
if (!pasta || !saida) {
  console.error('uso: node exportar_catalogo.js <catalogo/codigo> <saida.json>');
  process.exit(1);
}
let src = ['data.js', 'data2.js', 'pagesdata.js'].map((f) => fs.readFileSync(path.join(pasta, f), 'utf8')).join('\n');
src = src.replace(/\bconst (SPEC|INLINE|QSPEC|QOPTS|BGS|PAGES|IDEAS)\b/g, 'var $1');
const out = {};
new Function('out', `const window={},document={};${src}\nout.SPEC=SPEC;out.QSPEC=QSPEC;out.QOPTS=QOPTS;out.BGS=BGS;out.PAGES=PAGES;out.INLINE=INLINE;`)(out);
const par = (p) => (p || []).map(([nome, tipo, padrao, nota]) => ({ nome, tipo, padrao, nota }));
let n = 0;
const blocos = out.SPEC.map((s) => ({
  tipo: s.type,
  nome: s.nome,
  grupo: s.g,
  descricao: s.desc,
  parametros: par(s.par),
  exemplos: (s.ex || []).map((e, i) => ({ rotulo: e.l, bloco: { id: `${s.type}-${i + 1}`, ...e.b } })),
}));
blocos.forEach((b) => (n += b.exemplos.length));
const perguntas = out.QSPEC.map((q, i) => ({ modo: q.modo, nome: q.nome, descricao: q.desc, parametros: par(q.par), exemplo: { id: `pergunta-${i + 1}`, ...q.b } }));
const json = {
  origem: 'catalogo/codigo (data.js, data2.js, pagesdata.js)',
  blocos,
  perguntas,
  opcoesDePergunta: par(out.QOPTS),
  fundos: out.BGS.map(([id, nome, desc, extra]) => ({ id, nome, descricao: desc, ...(extra || {}) })),
  paginas: out.PAGES.map((p) => ({ tipo: p.tipo || p.type || p.id, nome: p.nome, parametros: par(p.par) })),
  formatacao: out.INLINE.map(([nome, sintaxe, exemplo]) => ({ nome, sintaxe, exemplo })),
};
fs.writeFileSync(saida, JSON.stringify(json, null, 1));
console.log(`${blocos.length} blocos, ${n} exemplos, ${perguntas.length} perguntas, ${json.paginas.length} páginas -> ${saida}`);
