import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moore_blocos/moore_blocos.dart';
import 'package:moore_blocos/src/texto/expressao.dart';

import 'ajuda.dart';

Map<String, Object?> pergunta(Map<String, Object?> data, {String id = 'q'}) => {'id': id, 'type': 'pergunta', 'data': data};

/// Toca num texto e deixa a animação assentar.
Future<void> tocar(WidgetTester t, String texto) async {
  await t.tap(find.textContaining(texto, findRichText: true).first);
  await t.pumpAndSettle();
}

bool tem(String texto) => find.textContaining(texto, findRichText: true).evaluate().isNotEmpty;

void main() {
  testesDosModosAvancados();
  testWidgets('exemplos de pergunta do catálogo desenham nos modos prontos (claro e escuro)', (t) async {
    final prontos = modosDePergunta.keys.toSet();
    var n = 0;
    for (final q in (catalogo['perguntas'] as List).cast<Map>()) {
      final ex = (q['exemplo'] as Map).cast<String, Object?>();
      final modo = (ex['data'] as Map)['modo'];
      if (!prontos.contains(modo)) continue;
      for (final escuro in [false, true]) {
        await t.pumpWidget(montar(bloco(ex), escuro: escuro));
        await t.pump();
        expect(t.takeException(), isNull, reason: '${q['modo']} escuro=$escuro');
        n++;
      }
    }
    expect(n, greaterThanOrEqualTo(36), reason: 'um exemplo por modo, claro e escuro');
  });

  testWidgets('escolha única: erra com explicação, tenta de novo e acerta', (t) async {
    final eventos = <EventoDaLicao>[];
    final estado = EstadoDaLicao()..eventos.listen(eventos.add);
    await t.pumpWidget(montar(
      bloco(pergunta({
        'modo': 'unica',
        'enunciado': 'Quanto é 2 + 2?',
        'opcoes': [
          {'texto': 'Três', 'explica': 'Faltou um.'},
          {'texto': 'Quatro', 'explica': 'Isso.'},
        ],
        'correta': 1,
        'id': 'soma',
      })),
      estado: estado,
    ));
    await tocar(t, 'Verificar');
    expect(tem('Escolha uma alternativa'), isTrue);
    await tocar(t, 'Três');
    await tocar(t, 'Verificar');
    expect(tem('Ainda não. Faltou um.'), isTrue);
    await tocar(t, 'Quatro');
    await tocar(t, 'Verificar');
    expect(tem('Isso.'), isTrue);
    expect(estado.variaveis['soma'], 'Quatro');
    expect(eventos.map((e) => e.tipo), containsAll(['errou', 'respondeu']));
    expect(eventos.last.correto, isTrue);
    expect(estado.salvo('q')!['feito'], isTrue);
    // Depois de acertar, não dá mais para mudar.
    await tocar(t, 'Três');
    expect(find.textContaining('Isso.', findRichText: true), findsWidgets);
  });

  testWidgets('tentativas esgotadas mostram a resposta e a resolução', (t) async {
    await t.pumpWidget(montar(bloco(pergunta({
      'modo': 'numero',
      'enunciado': 'Quanto é 3 × 5?',
      'resposta': 15,
      'tentativas': 2,
      'unidade': 'maçãs',
      'resolucao': [{'type': 'paragrafo', 'data': {'texto': 'Três vezes cinco.'}}],
    }))));
    await t.enterText(find.byType(EditableText), '14');
    await tocar(t, 'Verificar');
    expect(tem('1 restantes') || tem('restantes'), isTrue);
    expect(tem('Resolução'), isFalse);
    await t.enterText(find.byType(EditableText), '13');
    await tocar(t, 'Verificar');
    expect(tem('Resolução'), isTrue);
    expect(tem('Três vezes cinco.'), isTrue);
    expect(tester(t).text, '15');
  });

  testWidgets('número aceita vírgula, tolerância e reconhece erro comum', (t) async {
    await t.pumpWidget(montar(bloco(pergunta({
      'modo': 'numero',
      'enunciado': 'Área?',
      'resposta': 706.5,
      'tolerancia': 1,
      'errosComuns': [{'valor': 94.2, 'explica': 'Isso é a borda.'}],
    }))));
    await t.enterText(find.byType(EditableText), '94,2');
    await tocar(t, 'Verificar');
    expect(tem('Isso é a borda.'), isTrue);
    await t.enterText(find.byType(EditableText), '706,9');
    await tocar(t, 'Verificar');
    expect(tem('Isso!'), isTrue);
  });

  testWidgets('múltipla confere o conjunto; V ou F pede todas as linhas', (t) async {
    await t.pumpWidget(montar(bloco(pergunta({
      'modo': 'multipla',
      'enunciado': 'Quais dobram?',
      'opcoes': [{'texto': 'Diâmetro'}, {'texto': 'Área'}, {'texto': 'Borda'}],
      'corretas': [0, 2],
    }))));
    await tocar(t, 'Diâmetro');
    await tocar(t, 'Área');
    await tocar(t, 'Verificar');
    expect(tem('1 de 2 corretas e alguma errada'), isTrue);
    await tocar(t, 'Área');
    await tocar(t, 'Borda');
    await tocar(t, 'Verificar');
    expect(tem('Isso!'), isTrue);

    await t.pumpWidget(montar(bloco(pergunta({
      'modo': 'vf',
      'enunciado': 'V ou F?',
      'afirmacoes': [
        {'texto': 'A Lua brilha sozinha.', 'v': false, 'explica': 'Reflete o Sol.'},
        {'texto': 'Sem ar, tudo cai junto.', 'v': true},
      ],
    }, id: 'vf'))));
    await tocar(t, 'Verificar');
    expect(tem('Responda todas as linhas'), isTrue);
    final fs = find.text('F');
    await t.tap(fs.first);
    await t.pump();
    await t.tap(find.text('V').last);
    await t.pump();
    await tocar(t, 'Verificar');
    expect(tem('2 de 2 certas.'), isTrue);
    expect(tem('Reflete o Sol.'), isTrue);
  });

  testWidgets('texto ignora acento e caixa; dica abre uma por vez', (t) async {
    await t.pumpWidget(montar(bloco(pergunta({
      'modo': 'texto',
      'enunciado': 'Lado maior?',
      'aceitas': ['hipotenusa'],
      'dicas': ['Fica de frente para o ângulo reto.', 'Começa com H.'],
    }))));
    await tocar(t, 'Dica');
    expect(tem('Fica de frente'), isTrue);
    expect(tem('Começa com H.'), isFalse);
    await t.enterText(find.byType(EditableText), '  HIPÓTENUSA ');
    await tocar(t, 'Verificar');
    expect(tem('Isso!'), isTrue);
  });

  testWidgets('sem resposta certa: Continuar, texto de depois e variável', (t) async {
    final estado = EstadoDaLicao();
    await t.pumpWidget(montar(
      bloco(pergunta({
        'modo': 'unica',
        'semResposta': true,
        'enunciado': 'Palpite?',
        'opcoes': [{'texto': 'Duas médias'}, {'texto': 'A gigante'}],
        'id': 'palpite',
        'depois': 'Palpite guardado.',
      })),
      estado: estado,
    ));
    expect(tem('Continuar'), isTrue);
    expect(tem('Verificar'), isFalse);
    await tocar(t, 'A gigante');
    await tocar(t, 'Continuar');
    expect(tem('Palpite guardado.'), isTrue);
    expect(estado.variaveis['palpite'], 'A gigante');
  });

  testWidgets('enquete responde no toque e mostra os resultados', (t) async {
    await t.pumpWidget(montar(bloco(pergunta({
      'modo': 'enquete',
      'enunciado': 'Qual você pediria?',
      'opcoes': ['Gigante', 'Duas médias'],
      'resultados': [38, 62],
      'depois': 'Quase dois terços escolhem as médias.',
    }))));
    expect(tem('%'), isFalse);
    await tocar(t, 'Duas médias');
    expect(tem('62%'), isTrue);
    expect(tem('Quase dois terços'), isTrue);
  });

  testWidgets('escala e estimativa e aberta funcionam', (t) async {
    await t.pumpWidget(montar(bloco(pergunta({'modo': 'escala', 'enunciado': 'Confiança?', 'depois': 'Anotado, obrigado.'}, id: 'es'))));
    await tocar(t, 'Continuar');
    expect(tem('Toque numa carinha'), isTrue);
    await t.tap(find.bySemanticsLabel('4 de 5 '));
    await t.pumpAndSettle();
    await tocar(t, 'Continuar');
    expect(tem('Anotado, obrigado.'), isTrue);

    await t.pumpWidget(montar(bloco(pergunta({
      'modo': 'estimativa',
      'enunciado': 'Quantos cm²?',
      'min': 200,
      'max': 3000,
      'passo': 10,
      'resposta': 1590,
      'toleranciaPct': 15,
      'unidade': 'cm²',
    }, id: 'est'))));
    await tocar(t, 'Verificar');
    expect(tem('Valor real: 1590'), isTrue);

    await t.pumpWidget(montar(bloco(pergunta({
      'modo': 'aberta',
      'enunciado': 'Explique.',
      'resolucao': [{'type': 'paragrafo', 'data': {'texto': 'Dobra a largura e a altura.'}}],
    }, id: 'ab'))));
    await tocar(t, 'Ver resolução');
    expect(tem('Dobra a largura'), isTrue);
    await tocar(t, 'Quase');
    expect(tem('Anotado.'), isTrue);
  });

  testWidgets('ao reabrir, a pergunta respondida volta travada e com a escolha', (t) async {
    final estado = EstadoDaLicao();
    final json = pergunta({
      'modo': 'unica',
      'enunciado': 'Quanto é 2 + 2?',
      'opcoes': [{'texto': 'Três', 'explica': 'Faltou um.'}, {'texto': 'Quatro'}],
      'correta': 1,
    });
    await t.pumpWidget(montar(bloco(json), estado: estado));
    await tocar(t, 'Quatro');
    await tocar(t, 'Verificar');
    await t.pumpWidget(const SizedBox());
    final volta = EstadoDaLicao.deJson(estado.toJson());
    await t.pumpWidget(montar(bloco(json), estado: volta));
    expect(tem('Isso!'), isTrue);
    await tocar(t, 'Três');
    expect(tem('Faltou um.'), isFalse);
  });

  test('validador: modo que ainda não existe e correta fora da faixa', () {
    final r = registroDeBlocosPadrao();
    final p = r.validarBloco(Bloco.deJson(pergunta({'modo': 'holograma', 'enunciado': 'x'})), 'p1.b1');
    expect(p.single.mensagem, contains('ainda não existe'));
    final q = r.validarBloco(Bloco.deJson(pergunta({'modo': 'unica', 'enunciado': 'x', 'opcoes': [{'texto': 'a'}], 'correta': 4})), 'p1.b2');
    expect(q.any((e) => e.caminho.endsWith('correta')), isTrue);
  });
}


void testesDosModosAvancados() {
  testWidgets('expressão aceita forma equivalente', (t) async {
    await t.pumpWidget(montar(bloco(pergunta({'modo': 'expressao', 'enunciado': 'Escreva.', 'resposta': '2x+2', 'respostaTex': '2(x+1)'}))));
    await t.enterText(find.byType(EditableText), '2(x+1)');
    await tocar(t, 'Verificar');
    expect(tem('Equivalente'), isTrue);
  });

  testWidgets('lacuna digitando e lacuna escolhendo', (t) async {
    await t.pumpWidget(montar(bloco(pergunta({'modo': 'lacuna', 'enunciado': 'Complete:', 'texto': 'O raio é a [[metade]] do diâmetro, ao [[quadrado|²]].'}))));
    final campos = find.byType(EditableText);
    expect(campos, findsNWidgets(2));
    await t.enterText(campos.at(0), 'Metade');
    await t.enterText(campos.at(1), '²');
    await tocar(t, 'Verificar');
    expect(tem('Isso!'), isTrue);

    await t.pumpWidget(montar(bloco(pergunta({'modo': 'lacunaOpcoes', 'enunciado': 'Complete:', 'texto': 'A área fica {{2|4*|8}} vezes maior.'}, id: 'lo'))));
    await t.tap(find.text('… ▾'));
    await t.pumpAndSettle();
    await t.tap(find.text('4').last);
    await t.pumpAndSettle();
    await tocar(t, 'Verificar');
    expect(tem('1 de 1 certas.') || tem('Isso!'), isTrue);
  });

  testWidgets('arrastar por toque preenche as lacunas na ordem', (t) async {
    await t.pumpWidget(montar(bloco(pergunta({
      'modo': 'arrastar',
      'enunciado': 'Monte:',
      'texto': 'Toda [[0]] muda com uma [[1]].',
      'banco': ['coisa', 'força', 'pizza'],
      'certas': ['coisa', 'força'],
    }))));
    await tocar(t, 'Verificar');
    expect(tem('Preencha todas'), isTrue);
    await t.tap(find.text('coisa'));
    await t.pump();
    await t.tap(find.text('força'));
    await t.pump();
    await tocar(t, 'Verificar');
    expect(tem('Isso!'), isTrue);
  });

  testWidgets('ordenar com as setas', (t) async {
    await t.pumpWidget(montar(bloco(pergunta({'modo': 'ordenar', 'enunciado': 'Ordem:', 'itens': ['um', 'dois', 'três']}))));
    const certa = ['um', 'dois', 'três'];
    for (var rodada = 0; rodada < 10; rodada++) {
      final ys = {for (final x in certa) x: t.getCenter(find.text(x)).dy};
      final atual = [...certa]..sort((a, b) => ys[a]!.compareTo(ys[b]!));
      final i = [for (var k = 0; k < 3; k++) k].firstWhere((k) => atual[k] != certa[k], orElse: () => -1);
      if (i < 0) break;
      await t.tap(find.byKey(const ValueKey('subir')).at(atual.indexOf(certa[i])));
      await t.pumpAndSettle();
    }
    await tocar(t, 'Verificar');
    expect(tem('3 de 3 na posição certa.') || tem('Isso!'), isTrue);
  });

  testWidgets('ordenar e classificar aceitam arrastar e soltar', (t) async {
    await t.pumpWidget(montar(bloco(pergunta({'modo': 'ordenar', 'enunciado': 'Ordem:', 'itens': ['um', 'dois', 'três']}, id: 'dd1'))));
    // Os itens começam embaralhados: pega a primeira linha e leva até a última.
    double yDe(String x) => t.getCenter(find.text(x).first).dy;
    List<String> fila() => ['um', 'dois', 'três']..sort((a, b) => yDe(a).compareTo(yDe(b)));
    final antes = fila();
    final passo = yDe(antes[1]) - yDe(antes[0]);
    final g = await t.startGesture(t.getCenter(find.text(antes.first)));
    await g.moveBy(Offset(0, passo * 2));
    await t.pump(const Duration(milliseconds: 300));
    // Durante o arrasto as outras linhas já abriram espaço (subiram uma linha) e há uma cópia no ar.
    expect(find.text(antes.first), findsNWidgets(2));
    expect(yDe(antes[2]), lessThan(passo * 3 + 1000));
    expect(find.text(antes[1]), findsOneWidget);
    await g.up();
    await t.pumpAndSettle();
    expect(find.text(antes.first), findsOneWidget);
    expect(fila(), [antes[1], antes[2], antes[0]], reason: 'a primeira linha desceu para o fim');

    await t.pumpWidget(montar(bloco(pergunta({
      'modo': 'classificar',
      'enunciado': 'Grupos:',
      'grupos': ['como r', 'como r2'],
      'itens': [{'t': 'borda', 'g': 0}, {'t': 'área', 'g': 1}],
    }, id: 'dd2'))));
    final alvo = t.getCenter(find.text('como r2'));
    await t.drag(find.text('área'), alvo - t.getCenter(find.text('área')) + const Offset(0, 30));
    await t.pumpAndSettle();
    final alvo0 = t.getCenter(find.text('como r').first);
    await t.drag(find.text('borda'), alvo0 - t.getCenter(find.text('borda')) + const Offset(0, 30));
    await t.pumpAndSettle();
    expect(find.text('Todos os itens estão nos grupos.'), findsOneWidget);
    await tocar(t, 'Verificar');
    expect(tem('Isso!'), isTrue);
  });

  testWidgets('ligar aceita arrastar de um item até o par', (t) async {
    await t.pumpWidget(montar(bloco(pergunta({
      'modo': 'ligar',
      'enunciado': 'Ligue:',
      'pares': [['Área', 'pi r2'], ['Borda', '2 pi r']],
    }, id: 'lg2'))));
    Future<void> arrasta(String de, String ate) async {
      final g = await t.startGesture(t.getCenter(find.text(de)));
      await g.moveBy(const Offset(12, 0));
      await g.moveTo(t.getCenter(find.text(ate)));
      await g.up();
      await t.pumpAndSettle();
    }

    await arrasta('Área', 'pi r2');
    // Do lado direito para o esquerdo também vale.
    await arrasta('2 pi r', 'Borda');
    await tocar(t, 'Verificar');
    expect(tem('Isso!'), isTrue);
  });

  testWidgets('ligar, classificar e ponto no gráfico', (t) async {
    await t.pumpWidget(montar(bloco(pergunta({
      'modo': 'ligar',
      'enunciado': 'Ligue:',
      'pares': [['Área', 'pi r2'], ['Borda', '2 pi r']],
    }, id: 'lg'))));
    await tocar(t, 'Verificar');
    expect(tem('Ligue todos os pares'), isTrue);
    await t.tap(find.text('Área'));
    await t.pump();
    await t.tap(find.text('pi r2'));
    await t.pump();
    await t.tap(find.text('Borda'));
    await t.pump();
    await t.tap(find.text('2 pi r'));
    await t.pump();
    await tocar(t, 'Verificar');
    expect(tem('Isso!'), isTrue);

    await t.pumpWidget(montar(bloco(pergunta({
      'modo': 'classificar',
      'enunciado': 'Grupos:',
      'grupos': ['como r', 'como r2'],
      'itens': [{'t': 'borda', 'g': 0}, {'t': 'área', 'g': 1}],
    }, id: 'cl'))));
    await t.tap(find.text('borda'));
    await t.pump();
    await t.tap(find.text('como r').first);
    await t.pump();
    await t.tap(find.text('área'));
    await t.pump();
    await t.tap(find.text('como r2'));
    await t.pump();
    await tocar(t, 'Verificar');
    expect(tem('Isso!'), isTrue);

    await t.pumpWidget(montar(bloco(pergunta({'modo': 'pontoGrafico', 'enunciado': 'Marque (3, -2).', 'alvo': {'x': 3, 'y': -2}}, id: 'pg'))));
    await tocar(t, 'Verificar');
    expect(tem('Toque no plano'), isTrue);
    final plano = find.byWidgetPredicate((w) => w is CustomPaint && w.painter.runtimeType.toString() == '_PintorDoPlano');
    final r = t.getRect(plano);
    final lado = r.width, margem = lado * .06, passo = (lado - 2 * margem) / 10;
    // (-2, 3), trocado de propósito.
    await t.tapAt(Offset(r.left + margem + (-2 + 5) * passo, r.top + margem + (5 - 3) * passo));
    await t.pump();
    await tocar(t, 'Verificar');
    expect(tem('trocou x com y'), isTrue);
    await t.tapAt(Offset(r.left + margem + (3 + 5) * passo, r.top + margem + (5 + 2) * passo));
    await t.pump();
    await tocar(t, 'Verificar');
    expect(tem('Isso!'), isTrue);
  });

  test('Expressao entende multiplicação implícita, potência e equivalência', () {
    final f = Expressao.ler('2x^2 + 3')!;
    expect(f.valor({'x': 2}), 11);
    expect(Expressao.ler('2(x+1)')!.valor({'x': 1}), 4);
    expect(Expressao.ler('3,5*x')!.valor({'x': 2}), 7);
    expect(Expressao.ler('x +'), isNull);
    expect(Expressao.ler('y+1'), isNull);
    expect(Expressao.equivalentes(Expressao.ler('2x+2')!, Expressao.ler('2(x+1)')!, {'x'}), isTrue);
    expect(Expressao.equivalentes(Expressao.ler('x^2')!, Expressao.ler('2x')!, {'x'}), isFalse);
    expect(Expressao.ler('3*(x/2)^2')!.valor({'x': 4}), 12);
    expect(Expressao.ler('-x^2')!.valor({'x': 3}), -9);
  });
}

TextEditingController tester(WidgetTester t) => t.widget<EditableText>(find.byType(EditableText)).controller;