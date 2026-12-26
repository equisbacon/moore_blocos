# Changelog

## 0.10.0 - 2026-12-26

Páginas especiais, parte 2: os 12 tipos da rodada 3 do catálogo. Com isso o registro tem os 24 tipos de página.

- `manual`: faixa preta com marca e código, quadro de peças com desenho, passos numerados com figura, aviso de atenção amarelo e "Feito" que marca. `receita`: tempo, rendimento e dificuldade em pílulas, ingredientes que se riscam ao marcar, passos numerados e post-it final.
- `mapa`: pergaminho em traço de mão com rio, montanhas, árvores e rosa dos ventos; cada número abre uma pista que é uma pergunta (errar mostra a dica, acertar liga o caminho até o X). O mapa não trava o avançar. `dossie`: capa com carimbo, ficha por suspeito com foto presa por clipe, anotação à caneta e "Descartar"/"Reabrir" com carimbo de descartado.
- `verbete`: página de enciclopédia inventada com caixa de informações à direita (em cima, em tela estreita), sumário, seções e referências, sempre em fundo claro. `email`: caixa de entrada com lista e mensagem aberta (aceita blocos dentro da mensagem e anexo); abrir tira o negrito do não lido. `busca`: resultados falsos com Confio/Desconfio; o resultado fica verde ou vermelho e mostra o motivo.
- `terminal`: tela preta com texto digitado letra a letra (18 ms) e comandos que esperam o toque. Entra no `PassosDaPagina`: o avançar pula a digitação e roda o comando ("Rodar comando"), mostrar tudo termina o roteiro. Reduzir movimento mostra tudo de uma vez.
- `prova`: folha xerocada com nota circulada, alternativas a), b), c) e correção em vermelho. `bula`: letra miúda com seções em faixa preta. `cardapio`: fundo escuro, preços com pontilhado, combos em destaque e post-it no fim. `diario`: papel pautado com margem, letra de mão, desenho polaroid na margem e assinatura.
- Eventos novos para a lição: `marcou` e `completou` (manual, receita), `respondeu` (mapa), `descartou` e `reabriu` (dossiê), `abriu` (e-mail), `julgou` (busca), `rodou` (terminal).
- Apoio: `CaixaDeMarcar`, `Lupa`, `SinalDeAtencao` e `RelogioDesenhado` desenhados em código, `figuraDoCatalogo` (ilustração do catálogo ou imagem do app). Nenhuma fonte nova.
- Vitrine: os 12 tipos entram sozinhos na aba Páginas. 138 testes.

## 0.9.0 - 2026-12-24

Páginas especiais, parte 1: 12 dos 24 tipos de página do catálogo, além da página de conteúdo.

- Base: `DefinicaoDePagina` (como `DefinicaoDeBloco`, mas para páginas), registro com `registrarPagina`, `PaginaView` (monta pelo `tipo`; tipo desconhecido vira aviso) e `PaginaSimples`. O validador agora aponta tipo de página que não existe e campo obrigatório que falta, e percorre os blocos que moram dentro de uma página (folhas do livro, posts do feed).
- `PassosDaPagina`: a página diz ao botão avançar do app quando há passo adiante (`temMais`, `temAnterior`, `proximo`, `anterior`, `mostrarTudo`, `rotuloDoAvancar`). `ControladorDePagina` repassa. Cartas, livro, stories e curtos usam; chat e conteúdo por bloco também.
- `cartas`: pilha de cartas para arrastar (mais de 70 px troca), com Voltar/Próxima. `livro`: folhas de papel velho que viram sobre a lombada, cabeçalho corrente, folio, capitular em versalete, nota de margem e ornamento. `jornal`: nome gótico, manchete, gravura (nova ilustração `tree`), duas colunas de texto rico com a divisão na linha do meio e classificados. `carta`: papel pautado torto, selo picotado, lacre de cera e bilhete colado. `caderno`: furos, margem, pauta e letra de mão com marcas à mão (`data-rough` circle, strike e under, que também valem em qualquer texto rico).
- `podcast`: capa, onda de 56 barras que busca no tempo, voltar e avançar 15 s e transcrição que destaca a fala atual (tempo simulado). `chat`: conversa em que o aluno responde; as mensagens chegam com "digitando", a escolha sai como dele e a conversa segue pelo caminho escolhido.
- `blog`, `video` (página) e `feed`: capa com o personagem, tags, autor, comentários e respostas; player com Inscrever-se, curtir, salvar e capítulos; faixa de stories e posts do Insta. `curtos`: vídeos na vertical, um por tela, que se trocam deslizando. `stories`: barras de progresso (5 s por slide), toque nas laterais, adesivo e enquete que mostra o resultado e para o avanço automático.
- Fontes novas: IM Fell English SC (OFL) e Homemade Apple (Apache 2.0), em `fonts/OFL-livro-e-carta.txt`. `FonteBloco.livroTitulo` e `FonteBloco.carta`. `TipoDeIcone.joinha` e `chevCima`. `Paragrafo` aceita fonte, cor e tamanho da letra da capitular.
- Reduzir movimento: nada avança sozinho (stories), as folhas viram sem animação e o chat mostra tudo até a próxima escolha.
- Vitrine: aba Páginas, com cada tipo numa moldura de celular e os botões que o app teria. A aba Lição passa a montar pelo `PaginaView`. Faltam os 12 tipos do catálogo da rodada 3 (manual, receita, mapa, dossiê, verbete, e-mail, terminal, prova, bula, cardápio, busca, diário), que entram na 0.10.

## 0.8.0 - 2026-12-23

Últimos cinco blocos do catálogo: agora são 42 de 42.

- `resolvido`: enunciado com a solução escondida. O aluno abre um passo por vez ou tudo de uma vez; cada passo aceita qualquer bloco. O quanto foi aberto fica salvo e o evento `revelou` avisa a lição.
- `dicas`: botão "Quero uma dica (N disponíveis)" que passa a "Mais uma dica (N restantes)" e termina em "Acabaram as dicas". Salva o progresso e emite `abriu-dica`.
- `codigo`: cabeçalho com a linguagem e botão Copiar, numeração, linhas destacadas (`destacar` aceita números e faixas como `"2-4"`) e rolagem de lado em linha longa. Fonte JetBrains Mono (OFL, `fonts/OFL-jetbrains-mono.txt`), sem ligaduras.
- `html` e `incorporar`: o pacote não traz WebView. O app liga o que usa com `AmbienteDaLicao.construtorDeWeb` (recebe uma `PaginaIncorporada` com html, js, url, altura e `aoResultado`). Sem isso aparece um quadro tracejado que descreve o conteúdo. Resultado avisado pela página vira feedback ("Acertou!" ou "Ainda não.") e o evento `resultado`.
- `BotaoDeBloco`: botão em traço de mão compartilhado pelos blocos de atividade. `nomeDoNivel` agora é público.
- Vitrine: iframe de verdade nos blocos `html` e `incorporar` (via `package:web`), com exemplos novos de resolvido, html e código. A lição da pizza valida sem aviso nenhum. 94 testes.

## 0.7.0 - 2026-12-23

Gêneros falsos: cinco blocos novos, 37 dos 42 do catálogo.

- `piu` (apelido `y`): post curto no estilo Y, com avatar, selo de verificado, imagem, números, respostas e coração que curte e desfaz. Os ícones de ação encolhem em celular estreito.
- `fotogram` (apelido `insta`): post de foto com carrossel (setas, arrasto e pontinhos), coração e marcador que alternam, legenda e comentários.
- `chat`: conversa de grupo ou dupla com bolhas de texto, áudio (simulado, com transcrição), imagem e enquete que mostra a porcentagem depois do voto. `sequencia` faz as mensagens chegarem uma a uma e `digitando` mostra os pontinhos de quem está escrevendo; com "reduzir movimento" tudo aparece de uma vez.
- `notificacao`: aviso de celular que cai de cima, com ícone colorido pela inicial do app.
- `manchete`: recorte de jornal antigo (nome em letra gótica, filete duplo, título serifado), com o texto em duas colunas justificadas quando cabe e em uma coluna quando há marcação no texto.
- `AvatarDePessoa` e `pessoaDe`: rostos da Fernanda, do Matheus e do Moore vêm do `moore_motor`; Teo, Seu Antônio, Dona Ivone, Tio Geraldo e Newton são WebP novos de 192 px em `assets/personagens/avatares/`. Nome livre vira inicial colorida.
- Fontes novas (licença OFL, texto em `fonts/OFL-redes-e-jornal.txt`): Inter, UnifrakturMaguntia, Playfair Display e EB Garamond. Em `FonteBloco`: `rede`, `jornalNome`, `jornalTitulo`, `jornalTexto`.
- `TipoDeIcone` ganhou comentário, repostar, coração (vazio e cheio), visualizações, compartilhar, verificado, mais, enviar, salvar (vazio e cheio), setas laterais e enquete.
- Vitrine: exemplos extras para cada bloco novo. 90 testes.

## 0.6.3 - 2026-12-23

- `pergunta` (`ordenar`): arrasto refeito. A linha pega sai do fluxo, gira um pouco e ganha sombra enquanto acompanha o dedo; as outras escorregam para abrir espaço e uma vaga tracejada mostra onde ela vai cair; os números das linhas acompanham o lugar novo. Ao soltar, a linha assenta na vaga. As setas continuam valendo.

## 0.6.2 - 2026-12-23

Segundo feedback da vitrine.

- `tirinha`: balão e cauda são um caminho só (contorno e traço de lápis sem a linha que fechava o círculo na base da cauda).
- `seta` (modo `entre`): haste reta com a ponta alinhada à direção da haste (o tremor entortava o V) e parâmetro `posicao` (`esquerda`, `centro`, `direita`); `curva` abre o arco para o lado de dentro.
- `abas`: sem o risco roxo na aba selecionada.
- `formula`: a explicação da parte selecionada não tem mais borda lateral esquerda.
- `pergunta`: `ordenar` arrasta pela linha inteira (não só pelos pontinhos); `ligar` aceita arrastar de um item até o par, de qualquer lado, com uma linha tracejada que acompanha o dedo (o toque continua valendo).

## 0.6.1 - 2026-12-23

Ajustes a partir do feedback da vitrine.

- `tirinha`: refeita. Personagens de corpo inteiro (42 poses em `assets/personagens/hq/`, WebP sem perda, gerado por `tool/personagens_hq`), 14 cenários pintados com traço de mão (sala com papel de parede e sofá, noite, porta, mesa, cozinha, rua, escola, laboratório, foco), balões no mesmo desenho do catálogo (elipse ajustada ao texto, contorno de tinta com segundo traço, fala/pensamento/grito/sussurro/eletrônico, balões do mesmo personagem se juntam, sem colisão), narração em caixa, efeitos (`ono`, `zz`, `suor`, `brilho`, `exclamacao`, `interrogacao`, `raios`, `vibra`) e rough em quadro, personagens e cenário. `QuadroDeHQ` e `PlanoDoQuadro` ficam públicos.
- `personagem`: usa as poses de corpo inteiro e o balão novo.
- `animacao`: os quadros `mooF0` a `mooF3` apontavam para a mesma imagem, por isso a animação ficava parada. Agora cada um tem a sua pose e aceita `hq:c_happy` ou `hq:moore:feliz` para usar as poses de corpo inteiro.
- `formula`: estilo `toque` sem a borda quebrada (sublinhado à mão), rótulos de `setas` e `chamadas` com largura máxima e quebra de linha, setas desenhadas à mão.
- `seta`: ponta e haste desenhadas à mão, rótulo com borda (`desenharSetaMao`).
- `citacao` (manuscrita): bilhete de papel rasgado com fita, linhas fracas e leve inclinação, no lugar do fundo artificial.
- `acordeao`: seta que gira desenhada, cartão aberto com destaque; o spoiler ganha capa de lápis tracejada, "toque para revelar" e a etiqueta "resposta".
- `abas`: orelhas de pasta (a ativa se une ao conteúdo), rolagem lateral quando os títulos não cabem.
- `pergunta`: `ordenar` arrasta pelos pontinhos (ou segura a linha) e mantém as setas; `classificar` arrasta cada item para o grupo (ou de volta ao banco); `arrastar` (lacunas) arrasta na hora, sem segurar.
- `rascunho.dart` e `seta_mao.dart` em `lib/src/comum/`: tremor, tracejado e seta à mão reutilizáveis.
- Vitrine: exemplos novos do parágrafo (todos os recursos de texto), da tirinha e da animação.

## 0.6.0 - 2026-12-22

Mídia e fórmulas: `formula`, `seta`, `hotspots`, `antesDepois`, `agamotto`, `video`, `audio` (32 dos 42 blocos).

- `formula`: partes com cor, rótulo e explicação ao tocar; estilos `toque`, `setas` (seta curva por parte) e `chamadas` (etiqueta com seta); `papel: caderno` com fonte de mão.
- `seta`: modo `entre` (reta, curva ou dupla) e modo `mapa` (nós numa grade de 3 colunas, ligações com rótulo, tracejado, curva, seta dupla e cor).
- `hotspots`: pontos numerados sobre a imagem, texto abaixo ou flutuante.
- `antesDepois`: divisória arrastável com rótulos; `agamotto`: controle por passos com imagem e texto.
- `video` e `audio`: sem arquivo de mídia, simulam a linha do tempo (legendas, pausas com pergunta, transcrição que acompanha, velocidades). Reprodução real fica para o app.
- Ilustrações do catálogo desenhadas no pacote (`pizza`, `slices`, `tri`, `sky`, `plane`, `apple`, `shape`, `phoneShot`), também usadas pelo bloco `imagem` (`svg`).
- `IconeDesenhado`: play, pausa, repetir e setas desenhados (o navegador trocava ▶ por emoji).

## 0.5.0 - 2026-12-22

Dados: `tabela`, `numero` e `grafico` (24 dos 42 blocos).

- `tabela`: estilos simples, listrada, caderno (traço de mão, linha vermelha) e compara (true/false viram sim/não coloridos), `destacar`, rolagem lateral quando há muitas colunas.
- `numero`: contagem animada até o valor, `casas`, `prefixo`, `sufixo`; respeita "reduzir movimento".
- `grafico`: 10 tipos (linha, area, barras, barrasH, empilhadas, pizza, rosca, dispersao, radar, histograma) e 4 estilos (limpo, caderno, quadro, xkcd), tudo desenhado em CustomPainter. Dica ao tocar ou arrastar (linha de referência nos gráficos de linha), legenda, "Ver como tabela", anotações com seta, tendência, `inicioEmZero` (marca "eixo cortado"), histograma por `valores` e `faixas`.
- `formatarNumero`: números em pt-BR (vírgula decimal, ponto de milhar).

## 0.4.0 - 2026-12-21

Quadrinhos e personagens: 21 dos 42 blocos do catálogo.

- `tirinha`: quadros com cenário (sala, cozinha, quarto, rua, escola, laboratório, noite, almofada, foco), personagens com pose (vira a expressão dos PNGs do motor), balões em sequência ao toque, `toque` (aoTocar muda a pose), `animado: respirar`, `sairDoQuadro` e efeitos (`ono`, `zz`, `suor`, `brilho`, `exclamacao`, `interrogacao`).
- `BalaoHQ`: fala, pensamento, grito, sussurro, eletrônico e narração, com cauda apontando para quem fala.
- `personagem`: toque passa pelas falas e muda a pose.
- `animacao`: quadros em loop, pausa ao toque, respeita "reduzir movimento". Lottie ainda não.

## 0.3.1 - 2026-12-21

Os 10 modos de pergunta que faltavam (agora 19 de 19).

- Novos modos: `imagem`, `expressao`, `lacuna` (`[[a|b]]`), `lacunaOpcoes` (`{{a|b*|c}}`), `arrastar` (`[[n]]`, toque ou arraste), `ordenar` (arraste ou setas), `ligar`, `classificar`, `clicarImagem`, `pontoGrafico`.
- `Expressao`: leitor de expressões (multiplicação implícita, `^`, pi, sqrt, sin, ln...) que compara respostas por equivalência.
- `escala` usa o Moore em cinco expressões no lugar das carinhas.
- `CampoDeResposta.compacto`, `mostrarBalao(construir:)` e `ImagemReservada` públicos.

## 0.3.0 - 2026-12-21

Bloco `pergunta` com 9 dos 19 modos (o formato da lição da pizza v2 já funciona inteiro).

- Quadro da pergunta: nível, enunciado em texto ou blocos, Verificar/Continuar, dicas progressivas, tentativas, feedback (`seAcertar`, `seErrar`, `explica` por alternativa), resolução ao fim, `semResposta` com `depois`.
- Modos: `unica` (layout v/h, embaralhar com semente fixa), `multipla`, `vf`, `numero` (vírgula, tolerância, erros comuns), `texto` (sem acento e caixa), `estimativa` (Deslizante do motor), `enquete`, `escala` (carinhas desenhadas), `aberta` (autoavaliação acertei/quase/errei).
- Estado: resposta, tentativas e dicas voltam ao reabrir; `id` da pergunta vira a variável `{{id}}`; eventos `respondeu`, `errou` e `abriu-dica`; sons de acerto, erro e dica.
- `ModoDePergunta` é a interface para os modos que faltam; modo desconhecido vira aviso na validação.
- `CampoDeResposta`: campo de texto só com widgets (sem material).
- Carta colecionável redesenhada (moldura em degradê, janela com brilho, estrelas e barras).
- Faltam: imagem, expressao, lacuna, lacunaOpcoes, arrastar, ordenar, ligar, classificar, clicarImagem, pontoGrafico.

## 0.2.0 - 2026-12-21

Lista alternante, interação simples e biografia (6 blocos, 18 no total).

- `alternante`: linha do tempo ou ícones, zigue-zague em telas largas e um lado só no celular.
- `acordeao` (padrão e spoiler), `abas`, `flashcard` (vira em 3D, sem girar com "reduzir movimento"), `clique` (botão que abre o balão logo abaixo, sem overlay).
- `biografia` em três estilos: cartão, perfil de rede social e carta colecionável (raridade e atributos).
- Os blocos dentro de itens e abas entram na validação da lição.
- Sons de alternar nos toques; estado aberto/virado não é salvo (volta fechado).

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
