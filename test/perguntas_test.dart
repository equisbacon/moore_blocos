import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moore_blocos/moore_blocos.dart';

import 'ajuda.dart';

Map<String, Object?> pergunta(Map<String, Object?> data, {String id = 'q'}) => {'id': id, 'type': 'pergunta', 'data': data};

/// Toca num texto e deixa a animação assentar.
Future<void> tocar(WidgetTester t, String texto) async {
  await t.tap(find.textContaining(texto, findRichText: true).first);
  await t.pumpAndSettle();
}

bool tem(String texto) => find.textContaining(texto, findRichText: true).evaluate().isNotEmpty;

void main() {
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
    expect(n, greaterThanOrEqualTo(16));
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
    final p = r.validarBloco(Bloco.deJson(pergunta({'modo': 'ligar', 'enunciado': 'x'})), 'p1.b1');
    expect(p.single.mensagem, contains('ainda não existe'));
    final q = r.validarBloco(Bloco.deJson(pergunta({'modo': 'unica', 'enunciado': 'x', 'opcoes': [{'texto': 'a'}], 'correta': 4})), 'p1.b2');
    expect(q.any((e) => e.caminho.endsWith('correta')), isTrue);
  });
}

TextEditingController tester(WidgetTester t) => t.widget<EditableText>(find.byType(EditableText)).controller;
