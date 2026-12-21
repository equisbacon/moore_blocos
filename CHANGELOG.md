# Changelog

## 0.1.0 - 2026-12-21

Fundação do pacote e a página de conteúdo.

- Modelo da lição no formato editor.js do catálogo: `Licao`, `Pagina`, `Bloco`, `Tunes` (envelope `versao` + `licao`, como no JSON da pizza v2).
- Registro de blocos com validação por parâmetro (`RegistroDeBlocos`, `DefinicaoDeBloco`, `ParametroDeBloco`) e apelidos (`simulacao` → `interativo`).
- Tema dos blocos (`TemaBlocos`, `CoresBlocos` claro e escuro tirados do catálogo) por cima do `TemaMoore` do motor. Rascunho ligado por padrão nos desenhos.
- Texto rico: tags do catálogo (b, i, u, s, mark, code, kbd, sub, sup, small, big, a data-wiki, span data-tip/data-estilo/data-fala/data-cor), LaTeX em linha e `{{variavel}}` ao vivo.
- Os 10 tunes gerais (cor, fundo, espaco, largura, alinhar, giro, sombra, opacidade, fonte, traco).
- Os 9 fundos de página (padrao, cor, pontilhado, quadriculado, pautado, papel, quadro, planta e cor sólida).
- Página `conteudo` com revelar tudo (cascata), revelar bloco e rolagem.
- 12 blocos: paragrafo, titulo, lista, checklist, latex, anotacao, citacao, imagem, linha, container, divisor, interativo (motores do moore_motor, estado salvo e saídas em variáveis).
- `traco` (mao ou limpo) vale em qualquer bloco, como tune ou como `data.traco`; o rascunho global do tema é só o padrão.
- Imagem arredondada em traço de mão: contorno próprio (`ContornoMao`) amostrado de perto, sem diagonais nos cantos.
- Vitrine web em `example/` com os exemplos do catálogo, tabela de parâmetros, validador, JSON e as páginas da lição da pizza.
