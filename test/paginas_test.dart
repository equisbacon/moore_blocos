import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moore_blocos/moore_blocos.dart';
import 'package:moore_blocos/src/paginas/comum.dart' show CaixaDeMarcar;

import 'ajuda.dart';

/// Os 12 tipos especiais da 0.9.
const _originais = ['cartas', 'livro', 'jornal', 'carta', 'blog', 'video', 'curtos', 'stories', 'feed', 'chat', 'caderno', 'podcast'];

/// Os 12 da rodada 3 (0.10).
const _rodada3 = ['manual', 'receita', 'mapa', 'dossie', 'verbete', 'email', 'terminal', 'prova', 'bula', 'cardapio', 'busca', 'diario'];

/// Todos os tipos especiais (fora o `conteudo`).
const _especiais = [..._originais, ..._rodada3];

Map<String, Object?> _exemplo(String tipo) {
  final p = (catalogo['paginas'] as List).cast<Map>().firstWhere((p) => p['tipo'] == tipo);
  return (p['exemplo'] as Map).cast<String, Object?>();
}

/// Página dentro de uma tela de celular de altura fixa.
Widget _tela(Widget pagina, {Size tamanho = const Size(390, 800), bool reduzir = false}) => montar(
      MediaQuery(
        data: MediaQueryData(size: tamanho, disableAnimations: reduzir),
        child: SizedBox(width: tamanho.width, height: tamanho.height, child: pagina),
      ),
      tamanho: tamanho,
    );

Widget _pagina(Map<String, Object?> json, {ControladorDePagina? ctl, VoidCallback? fim, bool rolar = true}) =>
    PaginaView(key: UniqueKey(), pagina: Pagina.deJson(json), controlador: ctl, aoMostrarTudo: fim, rolar: rolar);

Future<void> _tocar(WidgetTester t, Finder f) async {
  await t.ensureVisible(f.first);
  await t.pump();
  await t.tap(f.first);
  await t.pump(const Duration(milliseconds: 250));
}

int _marcadas(WidgetTester t) => t.widgetList<CaixaDeMarcar>(find.byType(CaixaDeMarcar)).where((c) => c.marcada).length;

Future<void> _desmontar(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  await t.pump();
}

void main() {
  final r = registroDeBlocosPadrao();

  test('o registro tem conteúdo e as 24 páginas especiais', () {
    expect(r.paginas.map((p) => p.tipo), unorderedEquals(['conteudo', ..._especiais]));
    for (final p in r.paginas) {
      expect(p.nome, isNotEmpty, reason: p.tipo);
      expect(p.descricao, isNotEmpty, reason: p.tipo);
    }
  });

  test('cada parâmetro de página do catálogo existe na definição', () {
    // O catálogo lista os campos por linha ("local, data"); cada nome tem de
    // existir como parâmetro (ou ser documentado na mesma definição).
    for (final c in (catalogo['paginas'] as List).cast<Map>()) {
      final d = r.pagina(c['tipo'] as String);
      if (d == null) continue;
      final nomes = d.parametros.map((p) => p.nome).toSet();
      for (final par in (c['parametros'] as List).cast<Map>()) {
        for (final n in (par['nome'] as String).split(RegExp(r',\s*'))) {
          final limpo = n.trim();
          if (limpo.isEmpty || limpo == '—') continue;
          expect(nomes, contains(limpo), reason: '${c['tipo']}.$limpo');
        }
      }
    }
  });

  test('os exemplos do catálogo validam sem problema', () {
    for (final tipo in _especiais) {
      final l = Licao.deJson({'id': 'x', 'paginas': [_exemplo(tipo)]});
      expect(r.validarLicao(l), isEmpty, reason: tipo);
    }
  });

  test('página sem campo obrigatório é apontada', () {
    final l = Licao.deJson({'id': 'x', 'paginas': [{'tipo': 'cartas'}, {'tipo': 'hologramaQuantico'}]});
    final p = r.validarLicao(l);
    expect(p.map((x) => x.caminho), containsAll(['p1.cartas', 'p2.tipo']));
  });

  testWidgets('tipo de página desconhecido vira aviso, sem quebrar', (t) async {
    await t.pumpWidget(_tela(_pagina({'tipo': 'hologramaQuantico', 'blocos': []})));
    expect(find.textContaining('"hologramaQuantico" ainda não existe'), findsOneWidget);
  });

  for (final escuro in [false, true]) {
    testWidgets('os exemplos das páginas desenham (${escuro ? 'escuro' : 'claro'})', (t) async {
      for (final tipo in _especiais) {
        await t.pumpWidget(montar(MediaQuery(data: const MediaQueryData(size: Size(390, 800)), child: SizedBox(width: 390, height: 800, child: _pagina(_exemplo(tipo)))), escuro: escuro, tamanho: const Size(390, 800)));
        await t.pump(const Duration(milliseconds: 700));
        semErros(t, tipo);
        expect(find.byType(PaginaView), findsOneWidget, reason: tipo);
      }
      await _desmontar(t);
    });
  }

  testWidgets('em tela estreita (300 px) nenhuma página estoura', (t) async {
    for (final tipo in _especiais) {
      await t.pumpWidget(_tela(_pagina(_exemplo(tipo)), tamanho: const Size(300, 700)));
      await t.pump(const Duration(milliseconds: 700));
      semErros(t, tipo);
    }
    await _desmontar(t);
  });

  testWidgets('sem altura limitada as páginas de tela cheia ainda desenham', (t) async {
    for (final tipo in ['livro', 'chat', 'curtos', 'stories', 'terminal']) {
      await t.pumpWidget(montar(_pagina(_exemplo(tipo), rolar: false), tamanho: const Size(390, 800)));
      await t.pump(const Duration(milliseconds: 300));
      semErros(t, tipo);
    }
    await _desmontar(t);
  });

  group('cartas', () {
    testWidgets('o avançar passa de carta em carta e avisa no fim', (t) async {
      final ctl = ControladorDePagina();
      var fim = 0;
      await t.pumpWidget(_tela(_pagina(_exemplo('cartas'), ctl: ctl, fim: () => fim++)));
      await t.pump();
      expect(ctl.temMais, isTrue);
      expect(ctl.temAnterior, isFalse);
      expect(ctl.rotuloDoAvancar, 'Próximo cartão');
      for (var i = 0; i < 4; i++) {
        expect(ctl.proximo(), isTrue);
        await t.pump(const Duration(milliseconds: 400));
      }
      expect(ctl.temMais, isFalse);
      expect(ctl.rotuloDoAvancar, isNull);
      expect(ctl.proximo(), isFalse);
      expect(fim, 1);
      expect(ctl.anterior(), isTrue);
      await t.pump(const Duration(milliseconds: 400));
      expect(ctl.temMais, isTrue);
    });

    testWidgets('arrastar a carta de frente para o lado troca de carta', (t) async {
      final ctl = ControladorDePagina();
      await t.pumpWidget(_tela(_pagina(_exemplo('cartas'), ctl: ctl)));
      await t.pump();
      await t.drag(find.bySemanticsLabel(RegExp('Cartão 1 de 5')).hitTestable().first, const Offset(-160, 0), warnIfMissed: false);
      await t.pump(const Duration(milliseconds: 500));
      expect(ctl.temAnterior, isTrue);
    });

    testWidgets('arrasto curto volta para o lugar', (t) async {
      final ctl = ControladorDePagina();
      await t.pumpWidget(_tela(_pagina(_exemplo('cartas'), ctl: ctl)));
      await t.pump();
      await t.dragFrom(const Offset(200, 300), const Offset(-30, 0));
      await t.pump(const Duration(milliseconds: 500));
      expect(ctl.temAnterior, isFalse);
    });

    testWidgets('os botões Próxima e Voltar funcionam sem o app', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('cartas'))));
      await t.pump();
      await t.tap(find.text('Próxima ›'));
      await t.pump(const Duration(milliseconds: 400));
      await t.tap(find.text('‹ Voltar'));
      await t.pump(const Duration(milliseconds: 400));
      semErros(t, 'cartas');
    });
  });

  group('livro', () {
    testWidgets('vira a folha pelo avançar, com folio e cabeçalho', (t) async {
      final ctl = ControladorDePagina();
      var fim = 0;
      await t.pumpWidget(_tela(_pagina(_exemplo('livro'), ctl: ctl, fim: () => fim++)));
      await t.pump();
      expect(find.text('- 1 -'), findsOneWidget);
      expect(find.text('PRINCIPIA'), findsWidgets);
      expect(ctl.rotuloDoAvancar, 'Virar a folha');
      expect(ctl.proximo(), isTrue);
      await t.pump(const Duration(milliseconds: 900));
      expect(find.text('- 2 -'), findsOneWidget);
      expect(ctl.proximo(), isTrue);
      await t.pump(const Duration(milliseconds: 900));
      expect(ctl.temMais, isFalse);
      expect(fim, 1);
      expect(ctl.anterior(), isTrue);
    });

    testWidgets('sem controlador mostra os botões da própria página', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('livro'))));
      await t.pump();
      await t.tap(find.text('Virar a folha ›'));
      await t.pump(const Duration(milliseconds: 900));
      semErros(t, 'livro');
    });
  });

  group('chat', () {
    testWidgets('as mensagens chegam, o aluno escolhe e a conversa segue por aquele caminho', (t) async {
      var fim = 0;
      await t.pumpWidget(_tela(_pagina(_exemplo('chat'), fim: () => fim++), reduzir: true));
      await t.pump();
      expect(find.textContaining('vamos dividir a pizza', findRichText: true), findsOneWidget);
      expect(find.textContaining('Tanto faz', findRichText: true), findsOneWidget);
      expect(find.text('A gigante tem mais pizza'), findsOneWidget);
      expect(fim, 0);
      await t.tap(find.text('A gigante tem mais pizza'));
      await t.pump();
      await t.pump();
      expect(find.textContaining('45 é menor que 60', findRichText: true), findsOneWidget);
      expect(find.textContaining('Decidido. Gigante', findRichText: true), findsOneWidget);
      expect(find.textContaining('Ótimo, mais borda', findRichText: true), findsNothing);
      expect(fim, 1);
      semErros(t, 'chat');
    });

    testWidgets('com animação: aparece "digitando", depois a mensagem; o avançar adianta', (t) async {
      final ctl = ControladorDePagina();
      await t.pumpWidget(_tela(_pagina(_exemplo('chat'), ctl: ctl)));
      await t.pump(const Duration(milliseconds: 100));
      expect(find.textContaining('vamos dividir a pizza', findRichText: true), findsNothing);
      expect(find.bySemanticsLabel('Dona Ivone digitando'), findsOneWidget);
      await t.pump(const Duration(milliseconds: 900));
      expect(find.textContaining('vamos dividir a pizza', findRichText: true), findsOneWidget);
      expect(ctl.temMais, isTrue);
      expect(ctl.proximo(), isTrue);
      await t.pump();
      await t.pump(const Duration(milliseconds: 1000));
      semErros(t, 'chat');
      await _desmontar(t);
    });
  });

  group('stories', () {
    testWidgets('toque à direita avança, à esquerda volta; passa sozinho em 5 s', (t) async {
      final ctl = ControladorDePagina();
      await t.pumpWidget(_tela(_pagina(_exemplo('stories'), ctl: ctl)));
      await t.pump();
      expect(find.text('Dia de pizza'), findsOneWidget);
      await t.tapAt(const Offset(300, 400));
      await t.pump();
      expect(find.text('45 cm'), findsOneWidget);
      await t.tapAt(const Offset(30, 400));
      await t.pump();
      expect(find.text('Dia de pizza'), findsOneWidget);
      await t.pump(const Duration(milliseconds: 5100));
      expect(find.text('45 cm'), findsOneWidget);
      expect(ctl.temMais, isTrue);
      await _desmontar(t);
    });

    testWidgets('a enquete mostra os resultados, marca a certa e para o avanço automático', (t) async {
      final ctl = ControladorDePagina();
      var fim = 0;
      await t.pumpWidget(_tela(_pagina(_exemplo('stories'), ctl: ctl, fim: () => fim++)));
      await t.pump();
      ctl.proximo();
      await t.pump();
      ctl.proximo();
      await t.pump();
      expect(find.text('Qual dá mais pizza?'), findsOneWidget);
      await t.tap(find.text('2 de 30'));
      await t.pump();
      expect(find.text('2 de 30 · 59%'), findsOneWidget);
      expect(find.text('1 de 45 · 41%'), findsOneWidget);
      expect(find.textContaining('A gigante. 1590', findRichText: true), findsOneWidget);
      await t.pump(const Duration(seconds: 6));
      expect(find.text('Qual dá mais pizza?'), findsOneWidget, reason: 'votou: não avança sozinho');
      await _desmontar(t);
    });

    testWidgets('reduzir movimento: nada avança sozinho', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('stories')), reduzir: true));
      await t.pump(const Duration(seconds: 6));
      expect(find.text('Dia de pizza'), findsOneWidget);
    });
  });

  group('curtos', () {
    testWidgets('o avançar vai ao próximo vídeo e a dica some no último', (t) async {
      final ctl = ControladorDePagina();
      var fim = 0;
      await t.pumpWidget(_tela(_pagina(_exemplo('curtos'), ctl: ctl, fim: () => fim++)));
      await t.pump();
      expect(find.text('deslize'), findsOneWidget);
      expect(find.textContaining('1 gigante > 2 médias'), findsOneWidget);
      expect(ctl.proximo(), isTrue);
      await t.pump(const Duration(milliseconds: 500));
      await t.pump(const Duration(milliseconds: 500));
      expect(find.textContaining('POV: a gravidade'), findsOneWidget);
      expect(find.text('deslize'), findsNothing);
      expect(fim, 1);
      await _desmontar(t);
    });
  });

  group('podcast', () {
    testWidgets('tocar conta o tempo e destaca a fala atual; pausar para', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('podcast'))));
      await t.pump();
      expect(find.text('0:00'), findsOneWidget);
      expect(find.text('0:40'), findsOneWidget);
      await t.tap(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Tocar'));
      await t.pump(const Duration(seconds: 8));
      await t.pump();
      final marca = find.byWidgetPredicate((w) => w is Text && RegExp(r'^0:0[78]$').hasMatch(w.data ?? ''));
      expect(marca, findsOneWidget);
      final antes = (t.widget(marca) as Text).data;
      await t.tap(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Pausar'));
      await t.pump(const Duration(seconds: 2));
      expect((t.widget(marca) as Text).data, antes);
      await _desmontar(t);
    });

    testWidgets('pular 15 s e buscar pela onda', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('podcast'))));
      await t.pump();
      await t.tap(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Avançar 15 segundos'));
      await t.pump();
      expect(find.text('0:15'), findsOneWidget);
      await t.tap(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == 'Voltar 15 segundos'));
      await t.pump();
      expect(find.text('0:00'), findsOneWidget);
      await _desmontar(t);
    });
  });

  group('vídeo, feed, blog', () {
    testWidgets('inscrever-se alterna', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('video'))));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Inscrever-se'), findsOneWidget);
      await t.ensureVisible(find.text('Inscrever-se'));
      await t.tap(find.text('Inscrever-se'));
      await t.pump();
      expect(find.text('Inscrito'), findsOneWidget);
      expect(find.textContaining('384 mil km', findRichText: true), findsOneWidget);
      await _desmontar(t);
    });

    testWidgets('feed traz os stories e os posts do Insta', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('feed'))));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('Insta'), findsWidgets);
      expect(find.byType(PostInsta), findsWidgets);
      await _desmontar(t);
    });

    testWidgets('blog mostra título, tags e comentários', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('blog'))));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.textContaining('Testei 4 jeitos', findRichText: true), findsOneWidget);
      expect(find.text('não tentem em casa'), findsOneWidget);
      expect(find.text('3 comentários'), findsOneWidget);
      // Os blocos do post (campo `blocos` da página) aparecem entre o autor e os comentários.
      expect(find.textContaining('Sábado teve pizza gigante', findRichText: true), findsOneWidget);
      expect(find.textContaining('Quadrados', findRichText: true), findsOneWidget);
    });
  });

  group('jornal, carta e caderno', () {
    testWidgets('jornal: nome, manchete, duas colunas e classificados', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('jornal'))));
      await t.pump();
      expect(find.text('Gazeta de Woolsthorpe'), findsOneWidget);
      expect(find.textContaining('Peste fecha Cambridge', findRichText: true), findsOneWidget);
      expect(find.byType(ColunasDeJornal), findsOneWidget);
      expect(find.textContaining('CLASSIFICADOS', findRichText: true), findsOneWidget);
      // Todos os parágrafos aparecem, divididos em duas colunas.
      expect(find.textContaining('macieira', findRichText: true), findsWidgets);
      semErros(t, 'jornal');
    });

    testWidgets('carta: data, selo, lacre e bilhete', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('carta'))));
      await t.pump();
      expect(find.text('Cambridge, 5 de fevereiro de 1676'), findsOneWidget);
      expect(find.text('1 PENNY'), findsOneWidget);
      expect(find.text('IN'), findsOneWidget);
      expect(find.textContaining('Tem historiador', findRichText: true), findsOneWidget);
    });

    testWidgets('caderno: linhas com marca à mão (círculo e risco) desenham', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('caderno'))));
      await t.pump();
      expect(find.text('Cola da Fernanda'), findsOneWidget);
      expect(find.textContaining('≈ 1590', findRichText: true), findsOneWidget);
      semErros(t, 'caderno');
    });
  });

  group('rodada 3', () {
    testWidgets('manual: peças, passos, atenção e Feito que marca', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('manual'))));
      await t.pump();
      expect(find.text('MOORE KIT'), findsOneWidget);
      expect(find.text('M-01'), findsOneWidget);
      expect(find.text('Barbante 30 cm'), findsOneWidget);
      expect(find.textContaining('Maçã não é bola', findRichText: true), findsOneWidget);
      expect(find.text('Feito'), findsNWidgets(3));
      expect(_marcadas(t), 0);
      await _tocar(t, find.text('Feito'));
      expect(_marcadas(t), 1);
      await _tocar(t, find.text('Feito'));
      expect(_marcadas(t), 0);
      semErros(t, 'manual');
      await _desmontar(t);
    });

    testWidgets('receita: ingredientes se marcam e o post-it aparece', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('receita'))));
      await t.pump();
      expect(find.text('Modo de preparo'), findsOneWidget);
      expect(find.text('1 h 20'), findsOneWidget);
      expect(find.textContaining('Misture a farinha', findRichText: true), findsOneWidget);
      expect(find.textContaining('2,25 vezes', findRichText: true), findsOneWidget);
      expect(_marcadas(t), 0);
      await _tocar(t, find.textContaining('farinha', findRichText: true));
      expect(_marcadas(t), 1);
      semErros(t, 'receita');
      await _desmontar(t);
    });

    testWidgets('mapa: a pista abre, errar mostra a dica, acertar liga o caminho até o X', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('mapa'))));
      await t.pump();
      expect(find.text('Toque nos números em ordem.'), findsOneWidget);
      expect(find.text('X'), findsOneWidget);
      await _tocar(t, find.text('1'));
      expect(find.textContaining('área de um quadrado de lado 3', findRichText: true), findsOneWidget);
      await _tocar(t, find.text('6', findRichText: true));
      expect(find.textContaining('Lado vezes lado.', findRichText: true), findsOneWidget);
      await _tocar(t, find.text('9', findRichText: true));
      expect(find.textContaining('Siga para o rio', findRichText: true), findsOneWidget);
      await _tocar(t, find.text('2'));
      await _tocar(t, find.text('15 cm', findRichText: true));
      await _tocar(t, find.text('X'));
      await _tocar(t, find.text('4x', findRichText: true));
      expect(find.text('Mapa completo!'), findsOneWidget);
      semErros(t, 'mapa');
      await _desmontar(t);
    });

    testWidgets('dossiê: descartar carimba e reabrir tira o carimbo', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('dossie'))));
      await t.pump();
      expect(find.text('CONFIDENCIAL'), findsOneWidget);
      expect(find.text('DESCARTADO'), findsNothing);
      expect(find.text('Descartar'), findsNWidgets(2));
      await _tocar(t, find.text('Descartar'));
      expect(find.text('DESCARTADO'), findsOneWidget);
      expect(find.text('Reabrir'), findsOneWidget);
      await _tocar(t, find.text('Reabrir'));
      expect(find.text('DESCARTADO'), findsNothing);
      semErros(t, 'dossie');
      await _desmontar(t);
    });

    testWidgets('verbete: caixa de informações, sumário, seções e referências', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('verbete'))));
      await t.pump();
      expect(find.text('Moorepédia'), findsOneWidget);
      expect(find.text('Gato Moore', findRichText: true), findsNWidgets(2));
      expect(find.text('Conteúdo'), findsOneWidget);
      expect(find.text('1 Hábitos'), findsOneWidget);
      expect(find.text('Física'), findsOneWidget);
      expect(find.text('Referências'), findsOneWidget);
      expect(find.text('Felis catus', findRichText: true), findsOneWidget);
      semErros(t, 'verbete');
    });

    testWidgets('verbete em tela estreita põe a caixa em cima', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('verbete')), tamanho: const Size(300, 700)));
      await t.pump();
      expect(find.text('Felis catus', findRichText: true), findsOneWidget);
      semErros(t, 'verbete estreito');
    });

    testWidgets('e-mail: abrir outro e-mail troca a mensagem', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('email'))));
      await t.pump();
      expect(find.textContaining('proibido deixar caixas no hall', findRichText: true), findsOneWidget);
      expect(find.textContaining('olha esse vídeo', findRichText: true), findsNothing);
      await _tocar(t, find.text('FWD: URGENTE!!!'));
      expect(find.textContaining('olha esse vídeo', findRichText: true), findsOneWidget);
      expect(find.text('video_zap.mp4'), findsOneWidget);
      expect(find.textContaining('proibido deixar caixas no hall', findRichText: true), findsNothing);
      semErros(t, 'email');
      await _desmontar(t);
    });

    group('terminal', () {
      testWidgets('digita a saída, espera o comando e termina com o cursor', (t) async {
        var fim = 0;
        await t.pumpWidget(_tela(_pagina(_exemplo('terminal'), fim: () => fim++)));
        await t.pump();
        await t.pump(const Duration(milliseconds: 100));
        expect(find.textContaining('Bem'), findsOneWidget);
        expect(find.textContaining('Bem-vindo ao laboratório.'), findsNothing);
        await t.pump(const Duration(milliseconds: 800));
        expect(find.textContaining('Bem-vindo ao laboratório.'), findsOneWidget);
        expect(find.text('area --raio 15'), findsOneWidget);
        expect(fim, 0);
        await _tocar(t, find.text('area --raio 15'));
        await t.pump(const Duration(milliseconds: 1200));
        expect(find.textContaining('A = 3,14 x 15 x 15 = 706,5 cm2'), findsOneWidget);
        expect(find.text('area --raio 22.5'), findsOneWidget);
        await _tocar(t, find.text('area --raio 22.5'));
        await t.pump(const Duration(milliseconds: 1500));
        expect(find.textContaining('1589,6 cm2'), findsOneWidget);
        expect(find.textContaining('Fim.'), findsOneWidget);
        expect(fim, 1);
        semErros(t, 'terminal');
        await _desmontar(t);
      });

      testWidgets('o avançar pula a digitação e roda o comando; mostrar tudo termina', (t) async {
        final ctl = ControladorDePagina();
        var fim = 0;
        await t.pumpWidget(_tela(_pagina(_exemplo('terminal'), ctl: ctl, fim: () => fim++)));
        await t.pump();
        await t.pump(const Duration(milliseconds: 60));
        expect(ctl.temMais, isTrue);
        expect(ctl.proximo(), isTrue);
        await t.pump();
        expect(find.textContaining('Bem-vindo ao laboratório.'), findsOneWidget);
        expect(ctl.rotuloDoAvancar, 'Rodar comando');
        expect(ctl.proximo(), isTrue);
        await t.pump(const Duration(milliseconds: 100));
        expect(find.textContaining('area --raio 15'), findsOneWidget);
        ctl.mostrarTudo();
        await t.pump();
        await t.pump();
        expect(find.textContaining('1589,6 cm2'), findsOneWidget);
        expect(find.textContaining('Fim.'), findsOneWidget);
        expect(ctl.temMais, isFalse);
        expect(ctl.proximo(), isFalse);
        expect(fim, 1);
        await _desmontar(t);
      });

      testWidgets('reduzir movimento mostra o roteiro inteiro de uma vez', (t) async {
        var fim = 0;
        await t.pumpWidget(_tela(_pagina(_exemplo('terminal'), fim: () => fim++), reduzir: true));
        await t.pump();
        expect(find.textContaining('706,5 cm2'), findsOneWidget);
        expect(find.textContaining('Fim.'), findsOneWidget);
        expect(fim, 1);
        await _desmontar(t);
      });
    });

    testWidgets('prova: cabeçalho, nota circulada, alternativas e correção', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('prova'))));
      await t.pump();
      expect(find.text('Colégio Bom Exemplo'), findsOneWidget);
      expect(find.text('Prova de Matemática · 1998'), findsOneWidget);
      expect(find.text('4,5'), findsOneWidget);
      expect(find.text('a)'), findsOneWidget);
      expect(find.text('c)'), findsOneWidget);
      expect(find.textContaining('usou o diâmetro', findRichText: true), findsOneWidget);
      semErros(t, 'prova');
    });

    testWidgets('bula: títulos em caixa alta e rodapé', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('bula'))));
      await t.pump();
      expect(find.text('Gravidade 9,8'), findsOneWidget);
      expect(find.text('COMO FUNCIONA'), findsOneWidget);
      expect(find.text('EFEITOS COLATERAIS'), findsOneWidget);
      expect(find.textContaining('procure o chão', findRichText: true), findsOneWidget);
      semErros(t, 'bula');
    });

    testWidgets('cardápio: preços, destaques e post-it', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('cardapio'))));
      await t.pump();
      expect(find.text('Pizzaria do Raio'), findsOneWidget);
      expect(find.text('PIZZAS'), findsOneWidget);
      expect(find.text('R\$ 40'), findsOneWidget);
      expect(find.text('R\$ 80'), findsOneWidget);
      expect(find.text('R\$ 70'), findsOneWidget);
      expect(find.textContaining('Qual compensa mais?', findRichText: true), findsOneWidget);
      semErros(t, 'cardapio');
    });

    testWidgets('busca: confiar numa fonte boa acerta, confiar numa fonte ruim erra', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('busca'))));
      await t.pump();
      expect(find.text('a Lua cai na Terra?'), findsOneWidget);
      expect(find.text('Confio'), findsNWidgets(2));
      await _tocar(t, find.text('Confio').first);
      expect(find.textContaining('Isso.', findRichText: true), findsOneWidget);
      expect(find.textContaining('Fonte com autoria', findRichText: true), findsOneWidget);
      await _tocar(t, find.text('Confio').last);
      expect(find.textContaining('Não.', findRichText: true), findsOneWidget);
      expect(find.textContaining('Sem autor', findRichText: true), findsOneWidget);
      semErros(t, 'busca');
      await _desmontar(t);
    });

    testWidgets('diário: data, texto, desenho com legenda e assinatura', (t) async {
      await t.pumpWidget(_tela(_pagina(_exemplo('diario'))));
      await t.pump();
      expect(find.text('12 de março'), findsOneWidget);
      expect(find.text('Querido diário', findRichText: true), findsOneWidget);
      expect(find.textContaining('(a gigante, desenhada de memória)', findRichText: true), findsOneWidget);
      expect(find.text('- Fernanda', findRichText: true), findsOneWidget);
      semErros(t, 'diario');
    });
  });
}
