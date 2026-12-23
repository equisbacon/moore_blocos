import 'package:flutter_test/flutter_test.dart';
import 'package:moore_blocos/moore_blocos.dart';

import 'ajuda.dart';

void main() {
  final r = registroDeBlocosPadrao();

  test('registro padrão tem os 37 blocos da 0.7', () {
    expect(r.todos.map((d) => d.tipo), [
      'paragrafo', 'titulo', 'lista', 'checklist', 'alternante', 'latex', 'anotacao', 'citacao', 'biografia', 'clique', 'acordeao', 'abas', 'flashcard',
      'imagem', 'linha', 'container', 'divisor', 'interativo', 'pergunta', 'tirinha', 'personagem', 'animacao', 'tabela', 'numero', 'grafico', 'formula', 'seta', 'hotspots', 'antesDepois', 'agamotto', 'video', 'audio', 'piu', 'fotogram', 'chat', 'notificacao', 'manchete',
    ]);
    expect(r.definicao('simulacao')!.tipo, 'interativo');
    expect(r.conhece('resolvido'), isFalse);
  });

  test('cada parâmetro do catálogo existe na definição do bloco', () {
    for (final b in (catalogo['blocos'] as List).cast<Map>()) {
      final d = r.definicao(b['tipo'] as String);
      // O interativo segue o manifesto do motor, não a tabela antiga da simulação.
      if (d == null || d.tipo == 'interativo') continue;
      final nossos = {for (final p in d.parametros) p.nome};
      for (final p in (b['parametros'] as List).cast<Map>()) {
        for (final nome in (p['nome'] as String).split(RegExp(r'\s*[,|]\s*'))) {
          if (nome == 'svg' && d.tipo == 'imagem') continue;
          if (nome.contains('(balão)')) continue; // vive dentro de quadros[].baloes[]
          expect(nossos, contains(nome.trim()), reason: '${d.tipo}.$nome');
        }
      }
    }
  });

  test('exemplos do catálogo dos blocos prontos validam sem problema', () {
    for (final (tipo, rotulo, json) in exemplosDoCatalogo()) {
      if (!r.conhece(tipo)) continue;
      // Filhos de tipos das próximas versões (numero, seta) não contam aqui.
      final p = r.validarBloco(Bloco.deJson(json), tipo).where((e) => !e.mensagem.contains('ainda não existe')).toList();
      expect(p, isEmpty, reason: '$tipo/$rotulo: $p');
    }
  });

  test('validador aponta estilo, tipo e tune errados', () {
    final p = r.validarBloco(
      Bloco.deJson({
        'id': 'x',
        'type': 'container',
        'data': {
          'preset': 'neon',
          'blocos': [
            {'type': 'resolvido', 'data': {}},
            {'type': 'titulo', 'data': {'estilo': 'gritado'}, 'tunes': {'sombra': 'longa', 'piscar': true}},
          ],
        },
      }),
      'p1',
    );
    final textos = p.map((e) => e.toString()).toList();
    expect(textos, contains(startsWith('p1.x.preset')));
    expect(textos.any((t) => t.contains('"resolvido" ainda não existe')), isTrue);
    expect(textos, contains(startsWith('p1.x[1].estilo')));
    expect(textos, contains(startsWith('p1.x[1].tunes.sombra')));
    expect(textos, contains(startsWith('p1.x[1].tunes.piscar')));
    expect(textos.any((t) => t.contains('texto: obrigatório')), isTrue);
  });

  test('lição da pizza: só faltam os blocos das próximas versões', () {
    final l = Licao.deJson(lerFixture('pizza-escondida-v2.json'));
    final p = r.validarLicao(l);
    final faltam = {for (final e in p) if (e.mensagem.contains('ainda não existe')) RegExp(r'"(\w+)"').firstMatch(e.mensagem)![1]};
    expect(faltam, {'resolvido', 'dicas'});
    expect(p.where((e) => !e.mensagem.contains('ainda não existe')), isEmpty, reason: '$p');
  });
}
