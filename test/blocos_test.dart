import 'package:flutter/widgets.dart';
import 'package:flutter/services.dart' show SystemChannels;
import 'package:flutter_test/flutter_test.dart';
import 'package:moore_blocos/moore_blocos.dart';
import 'package:moore_motor/moore_motor.dart' show CaixaRascunho;

import 'ajuda.dart';

void main() {
  testesDaInteracao();
  final r = registroDeBlocosPadrao();
  final prontos = [for (final e in exemplosDoCatalogo()) if (r.conhece(e.$1)) e];

  test('há exemplos do catálogo para todos os blocos prontos menos interativo e pergunta (que têm testes próprios)', () {
    final comExemplo = {for (final e in prontos) e.$1};
    expect(comExemplo, containsAll(r.todos.map((d) => d.tipo).where((t) => t != 'interativo' && t != 'pergunta')));
  });

  for (final escuro in [false, true]) {
    for (final rascunho in [true, false]) {
      testWidgets('exemplos do catálogo desenham (${escuro ? 'escuro' : 'claro'}, ${rascunho ? 'rascunho' : 'limpo'})', (t) async {
        for (final (tipo, rotulo, json) in prontos) {
          await t.pumpWidget(montar(bloco(json), escuro: escuro, rascunho: rascunho, tamanho: const Size(390, 1400)));
          await t.pump(const Duration(milliseconds: 700));
          semErros(t, '$tipo/$rotulo');
          expect(find.byType(BlocoView), findsWidgets, reason: '$tipo/$rotulo');
        }
      });
    }
  }

  testWidgets('largura de celular estreito não estoura', (t) async {
    for (final (tipo, rotulo, json) in prontos) {
      await t.pumpWidget(montar(bloco(json), tamanho: const Size(300, 1600)));
      await t.pump(const Duration(milliseconds: 700));
      semErros(t, '$tipo/$rotulo');
    }
  });

  testWidgets('bloco desconhecido vira aviso, sem quebrar', (t) async {
    await t.pumpWidget(montar(bloco({'type': 'hologramaQuantico', 'data': {}})));
    expect(find.textContaining('"hologramaQuantico" ainda não existe'), findsOneWidget);
  });

  testWidgets('seta entre blocos: posição esquerda, centro e direita', (t) async {
    Future<double> centroX(String posicao) async {
      await t.pumpWidget(montar(bloco({'id': 'sp$posicao', 'type': 'seta', 'data': {'modo': 'entre', 'posicao': posicao}})));
      return t.getCenter(find.byWidgetPredicate((w) => w is CustomPaint && w.painter.runtimeType.toString() == '_PintorSetaEntre')).dx;
    }

    final e = await centroX('esquerda'), c = await centroX('centro'), d = await centroX('direita');
    expect(e < c && c < d, isTrue, reason: 'esquerda < centro < direita');
    expect(c, closeTo((e + d) / 2, 1), reason: 'o centro fica no meio da largura');
  });

  testWidgets('tunes: giro, largura, alinhar, opacidade e fundo', (t) async {
    await t.pumpWidget(montar(bloco({
      'id': 'a',
      'type': 'paragrafo',
      'data': {'texto': 'oi'},
      'tunes': {'giro': 3, 'largura': '50%', 'alinhar': 'centro', 'opacidade': .5, 'fundo': '#FFE4DC', 'traco': 'limpo'},
    })));
    expect(find.byType(Opacity), findsOneWidget);
    final caixa = t.getSize(find.byType(Moldura));
    expect(caixa.width, closeTo(200, 1));
    expect(find.byType(CaixaRascunho), findsNothing);
    final txt = t.widget<RichText>(find.byType(RichText).first);
    expect(txt.textAlign, TextAlign.center);
  });

  testWidgets('traço de mão é o padrão nas caixas; limpo desliga', (t) async {
    final json = {'id': 'n', 'type': 'anotacao', 'data': {'estilo': 'dica', 'texto': 'Chute antes.'}};
    await t.pumpWidget(montar(bloco(json)));
    expect(find.byType(CaixaRascunho), findsOneWidget);
    await t.pumpWidget(montar(bloco(json), rascunho: false));
    expect(find.byType(CaixaRascunho), findsNothing);
    await t.pumpWidget(montar(bloco({...json, 'tunes': {'traco': 'mao'}}), rascunho: false));
    expect(find.byType(CaixaRascunho), findsOneWidget);
    // traco também vale como parâmetro do próprio bloco.
    await t.pumpWidget(montar(bloco({'id': 'n', 'type': 'anotacao', 'data': {'estilo': 'dica', 'texto': 'x', 'traco': 'mao'}}), rascunho: false));
    expect(find.byType(CaixaRascunho), findsOneWidget);
    await t.pumpWidget(montar(bloco({'id': 'n', 'type': 'anotacao', 'data': {'estilo': 'dica', 'texto': 'x', 'traco': 'limpo'}})));
    expect(find.byType(CaixaRascunho), findsNothing);
  });

  testWidgets('imagem arredondada em traço de mão usa o contorno amostrado de perto', (t) async {
    await t.pumpWidget(montar(bloco({'id': 'i', 'type': 'imagem', 'data': {'url': 'svg:sky', 'estilo': 'arredondada'}})));
    expect(find.byType(ContornoMao), findsOneWidget);
    await t.pumpWidget(montar(bloco({'id': 'i', 'type': 'imagem', 'data': {'url': 'svg:sky', 'estilo': 'arredondada', 'traco': 'limpo'}})));
    expect(find.byType(ContornoMao), findsNothing);
  });

  testWidgets('checklist marca, salva e avisa ao completar', (t) async {
    final estado = EstadoDaLicao();
    final eventos = <EventoDaLicao>[];
    estado.eventos.listen(eventos.add);
    await t.pumpWidget(montar(
      bloco({'id': 'ck', 'type': 'checklist', 'data': {'itens': ['prato', 'barbante'], 'aoCompletar': 'pode começar!'}}),
      estado: estado,
    ));
    expect(find.text('0 de 2'), findsOneWidget);
    await t.tap(find.text('prato'));
    await t.pump();
    expect(find.text('1 de 2'), findsOneWidget);
    expect(estado.salvo('ck'), {'marcados': [0]});
    await t.tap(find.text('barbante'));
    await t.pump();
    expect(find.text('pode começar!'), findsOneWidget);
    await t.pump();
    expect(eventos.last.tipo, 'completou');
    // Volta salvo.
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(montar(bloco({'id': 'ck', 'type': 'checklist', 'data': {'itens': ['prato', 'barbante']}}), estado: estado));
    expect(find.text('2 de 2'), findsOneWidget);
  });

  testWidgets('variável da lição aparece no texto e muda junto', (t) async {
    final estado = EstadoDaLicao(variaveis: {'palpite': 2.5});
    await t.pumpWidget(montar(bloco({'type': 'paragrafo', 'data': {'texto': 'Você chutou {{palpite}} médias.'}}), estado: estado));
    expect(find.textContaining('2,5', findRichText: true), findsOneWidget);
    estado.definir('palpite', 3);
    await t.pump();
    expect(find.textContaining('chutou 3 médias', findRichText: true), findsOneWidget);
  });

  testWidgets('dica de termo abre balão ao tocar', (t) async {
    await t.pumpWidget(montar(bloco({'type': 'paragrafo', 'data': {'texto': 'o <span data-tip="Metade do diâmetro.">raio</span> da pizza'}})));
    await t.tapOnText(find.textRange.ofSubstring('raio'));
    await t.pump();
    expect(find.textContaining('Metade do diâmetro.', findRichText: true), findsOneWidget);
  });

  testWidgets('interativo monta um motor do moore-engine', (t) async {
    final pizza = Licao.deJson(lerFixture('pizza-escondida-v2.json'));
    final interativos = [for (final p in pizza.paginas) ...r.percorrer(p.blocos).where((b) => b.tipo == 'interativo')];
    expect(interativos, hasLength(12));
    await t.pumpWidget(montar(SingleChildScrollView(child: BlocoView(interativos.first)), tamanho: const Size(400, 1200)));
    await t.pump(const Duration(milliseconds: 500));
    semErros(t, interativos.first.id);
    expect(find.byType(InterativoDoBloco), findsOneWidget);
    expect(find.textContaining('não está registrado'), findsNothing);
  });

  testWidgets('simulacao antiga vira interativo', (t) async {
    await t.pumpWidget(montar(SingleChildScrollView(child: BlocoView(Bloco.deJson({
      'id': 's1',
      'type': 'simulacao',
      'data': {'componente': 'moore/poligonos-arquimedes', 'versao': '^1'},
    }))), tamanho: const Size(400, 1200)));
    await t.pump(const Duration(milliseconds: 500));
    semErros(t, 'simulacao');
    expect(find.byType(InterativoDoBloco), findsOneWidget);
  });
}

void testesDaInteracao() {
  testWidgets('acordeão abre e fecha; spoiler esconde até tocar', (t) async {
    await t.pumpWidget(montar(bloco({
      'id': 'ac',
      'type': 'acordeao',
      'data': {
        'estilo': 'spoiler',
        'itens': [
          {'titulo': 'Quem ganhou?', 'blocos': [{'type': 'paragrafo', 'data': {'texto': 'A Fernanda.'}}]},
        ],
      },
    })));
    expect(find.text('toque para revelar'), findsOneWidget);
    expect(find.textContaining('A Fernanda.', findRichText: true), findsNothing);
    await t.tap(find.text('Quem ganhou?'));
    await t.pumpAndSettle();
    expect(find.textContaining('A Fernanda.', findRichText: true), findsOneWidget);
    await t.tap(find.text('Quem ganhou?'));
    await t.pumpAndSettle();
    expect(find.textContaining('A Fernanda.', findRichText: true), findsNothing);
  });

  testWidgets('abas trocam o conteúdo', (t) async {
    await t.pumpWidget(montar(bloco({
      'id': 'ab',
      'type': 'abas',
      'data': {
        'abas': [
          {'titulo': 'Básico', 'blocos': [{'type': 'paragrafo', 'data': {'texto': 'Cabe 4 vezes.'}}]},
          {'titulo': 'Avançado', 'blocos': [{'type': 'paragrafo', 'data': {'texto': 'Área vezes k ao quadrado.'}}]},
        ],
      },
    })));
    expect(find.textContaining('Cabe 4', findRichText: true), findsOneWidget);
    await t.tap(find.text('Avançado'));
    await t.pumpAndSettle();
    expect(find.textContaining('Área vezes', findRichText: true), findsOneWidget);
    expect(find.textContaining('Cabe 4', findRichText: true), findsNothing);
  });

  testWidgets('flashcard vira ao tocar', (t) async {
    await t.pumpWidget(montar(bloco({'id': 'fc', 'type': 'flashcard', 'data': {'frente': 'Hipotenusa', 'verso': 'O maior lado.'}})));
    expect(find.textContaining('Hipotenusa', findRichText: true), findsOneWidget);
    await t.tap(find.textContaining('Hipotenusa', findRichText: true));
    await t.pumpAndSettle();
    expect(find.textContaining('O maior lado.', findRichText: true), findsOneWidget);
    expect(find.textContaining('Hipotenusa', findRichText: true), findsNothing);
  });

  testWidgets('botão com balão abre o conteúdo', (t) async {
    await t.pumpWidget(montar(bloco({
      'id': 'cl',
      'type': 'clique',
      'data': {'botao': 'Por quê?', 'depois': 'veja', 'blocos': [{'type': 'paragrafo', 'data': {'texto': 'Porque sim.'}}]},
    })));
    expect(find.textContaining('Porque sim', findRichText: true), findsNothing);
    await t.tap(find.text('Por quê?'));
    await t.pumpAndSettle();
    expect(find.textContaining('Porque sim', findRichText: true), findsOneWidget);
  });

  testWidgets('tirinha: balões aparecem um por vez ao toque; quadro com toque acorda o Moore', (t) async {
    await t.pumpWidget(montar(bloco({
      'id': 'tr',
      'type': 'tirinha',
      'data': {
        'quadros': [
          {
            'cenario': 'sala',
            'personagens': [{'quem': 'fernanda'}, {'quem': 'matheus'}],
            'baloes': [{'quem': 'fernanda', 'texto': 'Primeira fala'}, {'quem': 'matheus', 'texto': 'Segunda fala', 'tipo': 'grito'}],
          },
        ],
      },
    })));
    final sem = t.ensureSemantics();
    await t.pump(const Duration(milliseconds: 400));
    // Os balões são desenhados no canvas; o texto fica no rótulo de semântica.
    expect(find.bySemanticsLabel(RegExp('Primeira fala')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Segunda fala')), findsNothing);
    await t.tap(find.byType(QuadroDeHQ));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.bySemanticsLabel(RegExp('Segunda fala')), findsOneWidget);
    semErros(t, 'tirinha');
    sem.dispose();
  });

  testWidgets('personagem: cada toque passa para a fala seguinte e volta ao início', (t) async {
    await t.pumpWidget(montar(bloco({
      'id': 'pe',
      'type': 'personagem',
      'data': {
        'quem': 'moore',
        'falas': [{'texto': 'Que foi?'}, {'texto': 'Chega.'}],
      },
    })));
    final sem = t.ensureSemantics();
    final fala1 = find.bySemanticsLabel(RegExp(r'Que foi\?')), fala2 = find.bySemanticsLabel(RegExp('Chega'));
    expect(fala1, findsNothing);
    await t.tap(find.byType(PersonagemInterativo));
    await t.pump(const Duration(milliseconds: 300));
    expect(fala1, findsOneWidget);
    await t.tap(find.byType(PersonagemInterativo));
    await t.pump(const Duration(milliseconds: 300));
    expect(fala2, findsOneWidget);
    await t.tap(find.byType(PersonagemInterativo));
    await t.pump(const Duration(milliseconds: 300));
    expect(fala1, findsOneWidget);
    sem.dispose();
  });

  testWidgets('número grande conta até o valor final com vírgula e sufixo', (t) async {
    await t.pumpWidget(montar(bloco({
      'id': 'n',
      'type': 'numero',
      'data': {
        'itens': [
          {'valor': 1590, 'rotulo': 'cm²'},
          {'valor': 12.5, 'casas': 1, 'sufixo': '%', 'rotulo': 'a mais'},
        ],
      },
    })));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.text('1.590'), findsNothing);
    await t.pump(const Duration(seconds: 2));
    expect(find.text('1.590'), findsOneWidget);
    expect(find.text('12,5%'), findsOneWidget);
  });

  testWidgets('tabela: comparação vira sim/não e todos os estilos desenham', (t) async {
    for (final estilo in ['simples', 'listrada', 'caderno', 'compara']) {
      await t.pumpWidget(montar(bloco({
        'id': 'tb$estilo',
        'type': 'tabela',
        'data': {
          'estilo': estilo,
          'cabecalho': ['', 'A', 'B'],
          'linhas': [
            ['x', true, false],
            ['y', false, true],
          ],
          'destacar': [1],
        },
      })));
      await t.pump();
      semErros(t, 'tabela $estilo');
      expect(find.text('sim'), findsNWidgets(2), reason: estilo);
    }
  });

  testWidgets('gráfico: todos os tipos e estilos desenham, tocar mostra dica e a tabela abre', (t) async {
    const pizza = [['A', 6], ['B', 3], ['C', 1]];
    for (final tipo in tiposDeGrafico) {
      for (final estilo in estilosDeGrafico) {
        await t.pumpWidget(montar(bloco({
          'id': 'g$tipo$estilo',
          'type': 'grafico',
          'data': {
            'tipo': tipo,
            'estilo': estilo,
            'titulo': 'T',
            'eixoX': 'x',
            'eixoY': 'y',
            'unidade': 'u',
            'tendencia': true,
            'series': tipo == 'histograma'
                ? []
                : [
                    {'nome': 'S1', 'pontos': tipo == 'pizza' || tipo == 'rosca' ? pizza : [['A', 6], ['B', 3], ['C', 1], ['D', 4]]},
                    if (tipo != 'pizza' && tipo != 'rosca') {'nome': 'S2', 'pontos': [['A', 2], ['B', 5], ['C', 2], ['D', 3]]},
                  ],
            if (tipo == 'histograma') 'valores': [1, 2, 2, 3, 3, 3, 4, 4, 5],
            'anotacoes': [
              {'x': 'B', 'y': 3, 'texto': 'nota'},
            ],
          },
        }), tamanho: const Size(360, 900)));
        await t.pump();
        semErros(t, '$tipo/$estilo');
      }
    }
    // Dispersão e linha com x numérico.
    await t.pumpWidget(montar(bloco({
      'id': 'gn',
      'type': 'grafico',
      'data': {
        'tipo': 'linha',
        'series': [
          {'nome': 'a', 'pontos': [[0, 0], [1, 2], [2, 4]]},
          {'nome': 'b', 'pontos': [[0, 1], [1, 1], [2, 3]]},
        ],
      },
    }), tamanho: const Size(360, 900)));
    await t.pump();
    await t.tapAt(t.getCenter(find.byType(Grafico)));
    await t.pump();
    semErros(t, 'toque');
    await t.tap(find.textContaining('Ver como tabela'));
    await t.pump();
    expect(find.text('b'), findsWidgets);
    semErros(t, 'tabela do gráfico');
  });

  testWidgets('fórmula anotada: tocar numa parte mostra a explicação', (t) async {
    await t.pumpWidget(montar(bloco({
      'id': 'f',
      'type': 'formula',
      'data': {
        'estilo': 'setas',
        'partes': [
          {'tex': 'A', 'rotulo': 'área', 'cor': '#8A53FF', 'explica': 'Quanto de pizza tem.'},
          {'tex': '='},
          {'tex': 'r^2', 'rotulo': 'raio ao quadrado', 'explica': 'Dobrou o raio?'},
        ],
      },
    })));
    await t.pump();
    expect(find.text('Quanto de pizza tem.'), findsNothing);
    await t.tap(find.text('área'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('Quanto de pizza tem.'), findsOneWidget);
    semErros(t, 'formula');
  });

  testWidgets('hotspots: tocar no ponto abre o texto, nos dois modos', (t) async {
    for (final exibir in ['abaixo', 'flutuante']) {
      await t.pumpWidget(montar(bloco({
        'id': 'h$exibir',
        'type': 'hotspots',
        'data': {
          'svg': 'tri',
          'exibir': exibir,
          'pontos': [
            {'x': 50, 'y': 50, 'titulo': 'Hipotenusa', 'texto': 'O lado comprido.'},
            {'x': 50, 'y': 80, 'titulo': 'Cateto', 'texto': 'Um dos dois lados.'},
          ],
        },
      })));
      await t.pump();
      await t.tap(find.text('1'));
      await t.pump(const Duration(milliseconds: 300));
      expect(find.text('O lado comprido.'), findsOneWidget, reason: exibir);
      semErros(t, 'hotspots $exibir');
    }
  });

  testWidgets('vídeo simulado: toca, para na pergunta e continua depois de responder', (t) async {
    await t.pumpWidget(montar(bloco({
      'id': 'v',
      'type': 'video',
      'data': {
        'capa': 'sky',
        'duracao': 10,
        'legendas': [{'em': 0, 'texto': 'Primeira legenda'}],
        'pausas': [
          {'em': 2, 'pergunta': 'A Lua tem luz própria?', 'opcoes': ['Sim', 'Não'], 'correta': 1, 'seAcertar': 'Isso.', 'seErrar': 'Quase.'},
        ],
      },
    })));
    await t.pump();
    await t.tap(find.byType(IconeDesenhado).first);
    await t.pump(const Duration(milliseconds: 100));
    await t.pump(const Duration(milliseconds: 2400));
    expect(find.text('A Lua tem luz própria?'), findsOneWidget);
    await t.tap(find.text('Não'));
    await t.pump();
    expect(find.text('Isso.'), findsOneWidget);
    await t.tap(find.text('Continuar'));
    await t.pump();
    expect(find.text('A Lua tem luz própria?'), findsNothing);
    // desmonta com o relógio ainda correndo: não pode sobrar timer
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('áudio simulado: transcrição acompanha o tempo e a velocidade muda', (t) async {
    await t.pumpWidget(montar(bloco({
      'id': 'a',
      'type': 'audio',
      'data': {
        'programa': 'Papo',
        'titulo': 'Título',
        'duracao': 20,
        'transcricao': [
          {'em': 0, 'quem': 'fernanda', 'texto': 'Fala um.'},
          {'em': 5, 'quem': 'matheus', 'texto': 'Fala dois.'},
        ],
      },
    })));
    await t.pump();
    await t.tap(find.text('2x'));
    await t.tap(find.byType(IconeDesenhado).first);
    await t.pump(const Duration(milliseconds: 100));
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.textContaining('Fala dois.'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('agamotto e antes/depois respondem ao toque', (t) async {
    await t.pumpWidget(montar(bloco({
      'id': 'ag',
      'type': 'agamotto',
      'data': {
        'passos': [
          {'svg': ['slices', 4], 'rotulo': '4', 'texto': 'Quatro fatias.'},
          {'svg': ['slices', 8], 'rotulo': '8', 'texto': 'Oito fatias.'},
        ],
      },
    })));
    await t.pump();
    expect(find.text('Quatro fatias.'), findsOneWidget);
    await t.tap(find.text('8'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.text('Oito fatias.'), findsOneWidget);
    await t.pumpWidget(montar(bloco({
      'id': 'ad',
      'type': 'antesDepois',
      'data': {'antes': ['sky', 1], 'depois': ['sky', 0], 'rotuloAntes': 'noite', 'rotuloDepois': 'dia'},
    })));
    await t.pump();
    await t.dragFrom(t.getCenter(find.byType(AntesDepois)), const Offset(80, 0));
    await t.pump();
    semErros(t, 'antesDepois');
  });

  group('gêneros falsos', () {
    testWidgets('Y: curtir soma um, tocar de novo desfaz, y e piu são o mesmo bloco', (t) async {
      for (final tipo in ['piu', 'y']) {
        await t.pumpWidget(montar(bloco({
          'id': 'p1',
          'type': tipo,
          'data': {'quem': 'matheus', 'quando': '2 h', 'texto': 'Pizza é fração.', 'curtidas': 41, 'respostas': [
            {'quem': 'fernanda', 'quando': '1 h', 'texto': 'Isso aí.'},
          ]},
        })));
        await t.pump();
        expect(find.text('41'), findsOneWidget, reason: tipo);
        expect(find.text('Isso aí.'), findsOneWidget);
        await t.tap(find.byKey(const ValueKey('curtir')));
        await t.pump();
        expect(find.text('42'), findsOneWidget);
        await t.tap(find.byKey(const ValueKey('curtir')));
        await t.pump();
        expect(find.text('41'), findsOneWidget);
        semErros(t, tipo);
      }
    });

    testWidgets('Insta: passa o carrossel pelas setas e curte', (t) async {
      for (final tipo in ['fotogram', 'insta']) {
        await t.pumpWidget(montar(bloco({
          'id': 'f1',
          'type': tipo,
          'data': {
            'quem': 'fernanda',
            'local': 'Cozinha da vó',
            'imagens': [['pizza', 8, 300], ['slices', 16]],
            'curtidas': '87',
            'legenda': 'Domingo.',
            'comentarios': [{'quem': 'matheus', 'texto': 'Quero!'}],
          },
        })));
        await t.pump();
        final sem = t.ensureSemantics();
        expect(find.bySemanticsLabel(RegExp('Foto 1 de 2')), findsOneWidget, reason: tipo);
        await t.tap(find.byKey(const ValueKey('proxima')));
        await t.pumpAndSettle();
        expect(find.bySemanticsLabel(RegExp('Foto 2 de 2')), findsOneWidget);
        sem.dispose();
        await t.tap(find.byKey(const ValueKey('curtir')));
        await t.pump();
        semErros(t, tipo);
      }
    });

    testWidgets('chat: enquete mostra porcentagem depois do voto e áudio troca play por pausa', (t) async {
      await t.pumpWidget(montar(bloco({
        'id': 'c1',
        'type': 'chat',
        'data': {
          'grupo': 'Turma da pizza',
          'eu': 'fernanda',
          'mensagens': [
            {'quem': 'matheus', 'hora': '10:01', 'audio': {'duracao': 14, 'transcricao': 'Gente, olha isso.'}},
            {'quem': 'fernanda', 'hora': '10:02', 'texto': 'Chego já.'},
            {'quem': 'matheus', 'hora': '10:03', 'enquete': {'pergunta': 'Quem come mais?', 'opcoes': ['Eu', 'Moore'], 'votos': [3, 1]}},
          ],
        },
      })));
      await t.pump();
      expect(find.text('Gente, olha isso.'), findsOneWidget);
      expect(find.text('Toque para votar'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('opcao1')));
      await t.pump(const Duration(milliseconds: 700));
      expect(find.text('5 votos'), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('audio')));
      await t.pump(const Duration(milliseconds: 400));
      semErros(t, 'chat');
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('chat em sequência: mensagens entram uma a uma e o fim da animação não deixa nada pendente', (t) async {
      await t.pumpWidget(montar(bloco({
        'id': 'c2',
        'type': 'chat',
        'data': {
          'sequencia': true,
          'digitando': 'geraldo',
          'mensagens': [
            {'quem': 'ivone', 'hora': '8:00', 'texto': 'Bom dia'},
            {'quem': 'antonio', 'hora': '8:01', 'texto': 'Bom dia, gente'},
          ],
        },
      })));
      await t.pump();
      await t.pump(const Duration(seconds: 5));
      expect(find.text('Bom dia, gente'), findsOneWidget);
      semErros(t, 'chat sequência');
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('notificação e manchete mostram o conteúdo', (t) async {
      await t.pumpWidget(montar(bloco({
        'id': 'n1',
        'type': 'notificacao',
        'data': {'app': 'Pizzaria do Raio', 'cor': '#C0392B', 'titulo': 'Promoção relâmpago', 'texto': 'Metade do preço.'},
      })));
      await t.pump(const Duration(milliseconds: 700));
      expect(find.text('Pizzaria do Raio'), findsOneWidget);
      expect(find.text('agora'), findsOneWidget);
      expect(find.text('P'), findsOneWidget);
      semErros(t, 'notificação');
      await t.pumpWidget(montar(bloco({
        'id': 'm1',
        'type': 'manchete',
        'data': {
          'jornal': 'Gazeta de Woolsthorpe',
          'data': 'Outono de 1666',
          'preco': '1 pêni',
          'titulo': 'Maçã cai; ninguém se machuca',
          'texto': 'Um jovem de Cambridge, em visita à mãe, afirma ter visto uma maçã cair da árvore. A maçã, ouvida pela reportagem, confirmou o relato e disse que não houve dor nem prejuízo para as partes.',
        },
      })));
      await t.pump();
      expect(find.text('Gazeta de Woolsthorpe'), findsOneWidget);
      expect(find.text('1 PÊNI'), findsOneWidget);
      semErros(t, 'manchete');
    });
  });

  group('atividades e código', () {
    testWidgets('resolvido: mostra um passo por vez, "mostrar tudo" abre o resto e o estado fica salvo', (t) async {
      final estado = EstadoDaLicao();
      final json = {
        'id': 'res1',
        'type': 'resolvido',
        'data': {
          'nivel': 'intermediario',
          'enunciado': 'Quanto custa a pizza de 30 cm?',
          'passos': [
            {'titulo': 'Tamanhos', 'blocos': [{'type': 'paragrafo', 'data': {'texto': 'Razão 0,75.'}}]},
            {'titulo': 'Área', 'blocos': [{'type': 'paragrafo', 'data': {'texto': 'Quadrado: 0,5625.'}}]},
            {'blocos': [{'type': 'paragrafo', 'data': {'texto': 'Preço: 36.'}}]},
          ],
        },
      };
      await t.pumpWidget(montar(bloco(json), estado: estado));
      await t.pump();
      expect(find.text('Intermediário'), findsOneWidget);
      expect(find.text('Razão 0,75.', findRichText: true), findsNothing);
      await t.tap(find.text('Mostrar passo 1'));
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('Passo 1: Tamanhos'), findsOneWidget);
      expect(find.text('Passo 2: Área'), findsNothing);
      expect(find.text('Mostrar passo 2'), findsOneWidget);
      await t.tap(find.text('Mostrar tudo'));
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('Passo 2: Área'), findsOneWidget);
      expect(find.text('Passo 3'), findsOneWidget);
      expect(find.text('Pronto'), findsOneWidget);
      expect(estado.salvo('res1')!['vistos'], 3);
      expect(estado.historico.map((e) => e.tipo), contains('revelou'));
      // Voltar à página: o que já foi aberto continua aberto.
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(montar(bloco(json), estado: estado));
      await t.pump(const Duration(milliseconds: 500));
      expect(find.text('Passo 3'), findsOneWidget);
      semErros(t, 'resolvido');
    });

    testWidgets('dicas: o botão conta as dicas e apaga no fim', (t) async {
      final estado = EstadoDaLicao();
      await t.pumpWidget(montar(bloco({
        'id': 'd1',
        'type': 'dicas',
        'data': {'problema': 'Quantas médias cabem na gigante?', 'dicas': ['Compare áreas.', 'Razão 1,5.']},
      }), estado: estado));
      await t.pump();
      expect(find.text('Quero uma dica (2 disponíveis)'), findsOneWidget);
      await t.tap(find.text('Quero uma dica (2 disponíveis)'));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Compare áreas.'), findsOneWidget);
      expect(find.text('Mais uma dica (1 restante)'), findsOneWidget);
      await t.tap(find.text('Mais uma dica (1 restante)'));
      await t.pump(const Duration(milliseconds: 400));
      expect(find.text('Razão 1,5.'), findsOneWidget);
      expect(find.text('Acabaram as dicas'), findsOneWidget);
      expect(estado.historico.where((e) => e.tipo == 'abriu-dica').length, 2);
      semErros(t, 'dicas');
    });

    testWidgets('código: numera, destaca faixas e copia para a área de transferência', (t) async {
      String? copiado;
      t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copiado = (call.arguments as Map)['text'] as String?;
        return null;
      });
      addTearDown(() => t.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await t.pumpWidget(montar(bloco({
        'id': 'cod1',
        'type': 'codigo',
        'data': {'linguagem': 'python', 'destacar': [2, '3-4'], 'codigo': 'a = 1\nb = 2\nc = 3\nprint(a + b + c)\n'},
      })));
      await t.pump();
      expect(find.text('python'), findsOneWidget);
      expect(find.text('print(a + b + c)'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
      expect(find.text('5'), findsNothing, reason: 'a quebra de linha final não vira linha');
      expect(linhasDestacadas([2, '3-4', 'x']), {2, 3, 4});
      await t.tap(find.text('Copiar'));
      await t.pump();
      expect(copiado, startsWith('a = 1'));
      expect(find.text('Copiado'), findsOneWidget);
      await t.pump(const Duration(seconds: 2));
      expect(find.text('Copiar'), findsOneWidget);
      await t.pumpWidget(const SizedBox());
    });

    testWidgets('html e incorporar: sem WebView mostram o quadro; com o construtor do app, entregam a página e o resultado vira feedback', (t) async {
      await t.pumpWidget(montar(bloco({
        'id': 'inc1',
        'type': 'incorporar',
        'data': {'servico': 'GeoGebra', 'url': 'https://exemplo.org/pendulo', 'altura': 300},
      })));
      await t.pump();
      expect(find.text('GeoGebra'), findsOneWidget);
      expect(find.text('https://exemplo.org/pendulo'), findsOneWidget);
      semErros(t, 'incorporar sem webview');

      PaginaIncorporada? recebida;
      final estado = EstadoDaLicao();
      await t.pumpWidget(Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery(
          data: const MediaQueryData(size: Size(400, 900)),
          child: AmbienteDaLicao(
            registro: registroDeBlocosPadrao(),
            estado: estado,
            construtorDeWeb: (context, p) {
              recebida = p;
              return const SizedBox.expand(key: ValueKey('webview'));
            },
            child: TemaBlocos.padrao(
              child: DefaultTextStyle(
                style: FonteBloco.leitura.estilo(),
                child: BlocoView(Bloco.deJson({
                  'id': 'h1',
                  'type': 'html',
                  'data': {'altura': 170, 'html': '<p>oi</p>', 'js': 'x()', 'conta': true},
                })),
              ),
            ),
          ),
        ),
      ));
      await t.pump();
      expect(find.byKey(const ValueKey('webview')), findsOneWidget);
      expect(recebida!.html, '<p>oi</p>');
      expect(recebida!.altura, 170);
      recebida!.aoResultado!(true);
      await t.pump();
      expect(find.text('Acertou!'), findsOneWidget);
      final e = estado.historico.last;
      expect((e.tipo, e.correto, e.valores['conta']), ('resultado', true, true));
      semErros(t, 'html');
    });
  });
}
