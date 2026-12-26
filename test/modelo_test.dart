import 'dart:ui' show Color;

import 'package:flutter_test/flutter_test.dart';
import 'package:moore_blocos/moore_blocos.dart';

import 'ajuda.dart';

void main() {
  test('bloco lê id, type, data e tunes', () {
    final b = Bloco.deJson({
      'id': 'b9',
      'type': 'anotacao',
      'data': {'estilo': 'info', 'texto': 'Oi'},
      'tunes': {'cor': '#D9468F', 'fonte': 'mao', 'giro': -1.5, 'sombra': 'dura', 'espaco': 20, 'largura': '70%', 'inventado': 1},
    });
    expect(b.tipo, 'anotacao');
    expect(b['texto'], 'Oi');
    expect(b.tunes.giro, -1.5);
    expect(b.tunes.espaco, 20);
    expect(b.tunes.largura!.porcento, isTrue);
    expect(b.tunes.largura!.valor, 70);
    expect(b.tunes.extras, {'inventado': 1});
    final volta = Bloco.deJson(b.toJson());
    expect(volta.toJson(), b.toJson());
  });

  test('medidas css', () {
    expect(Medida.ler(240)!.emPx(400), 240);
    expect(Medida.ler('240px')!.emPx(400), 240);
    expect(Medida.ler('50%')!.emPx(400), 200);
    expect(Medida.ler('largo'), isNull);
  });

  test('cores css e nomes', () {
    const c = CoresBlocos.claro;
    expect(c.ler('#8A53FF'), const Color(0xFF8A53FF));
    expect(c.ler('#fff'), const Color(0xFFFFFFFF));
    expect(c.ler('#8A53FF80'), const Color(0x808A53FF));
    expect(c.ler('rgb(255, 0, 0)'), const Color(0xFFFF0000));
    expect(c.ler('rgba(0,0,0,.5)')!.a, closeTo(.5, .01));
    expect(c.ler('roxo'), c.roxo);
    expect(c.ler('var(--purd)'), c.roxoTexto);
    expect(CoresBlocos.escuroPadrao.ler('var(--purd)'), CoresBlocos.escuroPadrao.roxoTexto);
    expect(c.ler('nada'), isNull);
  });

  test('fundo cor ajusta o texto ao claro ou escuro da cor', () {
    expect(CoresBlocos.claro.sobreCor(const Color(0xFF8A53FF)).escuro, isTrue);
    expect(CoresBlocos.claro.sobreCor(const Color(0xFFDCEBFF)).escuro, isFalse);
  });

  test('lição da pizza v2 abre inteira e volta igual', () {
    final json = lerFixture('pizza-escondida-v2.json');
    final l = Licao.deJson(json);
    expect(l.id, 'pizza-escondida');
    expect(l.versaoFormato, '0.2');
    expect(l.paginas, hasLength(13));
    expect(l.paginas.first.blocos, hasLength(6));
    expect(l.dados['wiki'], isA<Map>());
    final volta = Licao.deJson(l.toJson());
    expect(volta.paginas.length, 13);
    expect(volta.paginas[3].revelar, l.paginas[3].revelar);
    final r = registroDeBlocosPadrao();
    expect(r.percorrer(volta.paginas.expand((p) => p.blocos)).length, r.percorrer(l.paginas.expand((p) => p.blocos)).length);
  });

  test('todos os exemplos do catálogo voltam iguais pelo modelo', () {
    var n = 0;
    for (final (tipo, rotulo, json) in exemplosDoCatalogo()) {
      final b = Bloco.deJson(json);
      expect(Bloco.deJson(b.toJson()).toJson(), b.toJson(), reason: '$tipo/$rotulo');
      n++;
    }
    expect(n, greaterThan(100));
  });
}
