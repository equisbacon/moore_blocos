import '../blocos/atividades/interativo.dart';
import '../blocos/destaques/anotacao.dart';
import '../blocos/destaques/biografia.dart';
import '../blocos/destaques/citacao.dart';
import '../blocos/interacao/abas.dart';
import '../blocos/interacao/acordeao.dart';
import '../blocos/interacao/clique.dart';
import '../blocos/interacao/flashcard.dart';
import '../blocos/layout/container.dart';
import '../blocos/perguntas/pergunta.dart';
import '../blocos/layout/divisor.dart';
import '../blocos/layout/linha.dart';
import '../blocos/matematica/latex.dart';
import '../blocos/midia/imagem.dart';
import '../blocos/texto/alternante.dart';
import '../blocos/texto/checklist.dart';
import '../blocos/texto/lista.dart';
import '../blocos/texto/paragrafo.dart';
import '../blocos/dados/grafico.dart';
import '../blocos/dados/numero.dart';
import '../blocos/dados/tabela.dart';
import '../blocos/layout/seta.dart';
import '../blocos/matematica/formula.dart';
import '../blocos/midia/agamotto.dart';
import '../blocos/midia/antes_depois.dart';
import '../blocos/midia/audio.dart';
import '../blocos/midia/hotspots.dart';
import '../blocos/midia/video.dart';
import '../blocos/atividades/codigo.dart';
import '../blocos/atividades/dicas.dart';
import '../blocos/atividades/resolvido.dart';
import '../blocos/atividades/web.dart';
import '../blocos/quadrinhos/animacao.dart';
import '../blocos/redes/chat.dart';
import '../blocos/redes/fotogram.dart';
import '../blocos/redes/manchete.dart';
import '../blocos/redes/notificacao.dart';
import '../blocos/redes/piu.dart';
import '../blocos/quadrinhos/personagem.dart';
import '../blocos/quadrinhos/tirinha.dart';
import '../blocos/texto/titulo.dart';
import '../paginas/caderno.dart';
import '../paginas/carta.dart';
import '../paginas/cartas.dart';
import '../paginas/chat_pagina.dart';
import '../paginas/conteudo.dart';
import '../paginas/curtos_stories.dart';
import '../paginas/definicao.dart';
import '../paginas/jornal.dart';
import '../paginas/livro.dart';
import '../paginas/manual.dart';
import '../paginas/mapa_dossie.dart';
import '../paginas/papeis.dart';
import '../paginas/podcast.dart';
import '../paginas/social.dart';
import '../paginas/terminal.dart';
import '../paginas/wiki_email.dart';
import 'definicao.dart';
import 'registro.dart';

/// Blocos prontos nesta versão, na ordem do catálogo.
const blocosPadrao = <DefinicaoDeBloco>[
  DefParagrafo(),
  DefTitulo(),
  DefLista(),
  DefChecklist(),
  DefAlternante(),
  DefLatex(),
  DefAnotacao(),
  DefCitacao(),
  DefBiografia(),
  DefClique(),
  DefAcordeao(),
  DefAbas(),
  DefFlashcard(),
  DefImagem(),
  DefLinha(),
  DefContainer(),
  DefDivisor(),
  DefInterativo(),
  DefPergunta(),
  DefTirinha(),
  DefPersonagem(),
  DefAnimacao(),
  DefTabela(),
  DefNumero(),
  DefGrafico(),
  DefFormula(),
  DefSeta(),
  DefHotspots(),
  DefAntesDepois(),
  DefAgamotto(),
  DefVideo(),
  DefAudio(),
  DefPiu(),
  DefFotogram(),
  DefChat(),
  DefNotificacao(),
  DefManchete(),
  DefResolvido(),
  DefDicas(),
  DefHtml(),
  DefIncorporar(),
  DefCodigo(),
];

/// Tipos de página prontos nesta versão, na ordem do catálogo.
const paginasPadrao = <DefinicaoDePagina>[
  DefConteudoPagina(),
  DefCartas(),
  DefLivro(),
  DefJornal(),
  DefCarta(),
  DefBlog(),
  DefVideoPagina(),
  DefCurtos(),
  DefStories(),
  DefFeed(),
  DefChatPagina(),
  DefCaderno(),
  DefPodcast(),
  // Rodada 3 do catálogo (0.10).
  DefManual(),
  DefReceita(),
  DefMapa(),
  DefDossie(),
  DefVerbete(),
  DefEmail(),
  DefTerminal(),
  DefProva(),
  DefBula(),
  DefCardapio(),
  DefBusca(),
  DefDiario(),
];

/// Registro com todos os blocos e páginas prontos.
RegistroDeBlocos registroDeBlocosPadrao() => RegistroDeBlocos()
  ..registrarTodos(blocosPadrao)
  ..registrarPaginas(paginasPadrao);
