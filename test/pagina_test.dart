import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moore_blocos/moore_blocos.dart';

import 'ajuda.dart';

Pagina _pagina({String revelar = 'tudo', String fundo = 'padrao', String id = 'p1'}) => Pagina.deJson({
      'id': id,
      'revelar': revelar,
      'fundo': fundo,
      'blocos': [
        {'id': 't1', 'type': 'titulo', 'data': {'texto': 'Fatiar até virar retângulo'}},
        {'id': 'a', 'type': 'paragrafo', 'data': {'texto': 'primeiro'}},
        {'id': 'b', 'type': 'paragrafo', 'data': {'texto': 'segundo'}},
        {'id': 't2', 'type': 'titulo', 'data': {'texto': 'E agora?', 'nivel': 3}},
        {'id': 'c', 'type': 'paragrafo', 'data': {'texto': 'terceiro'}},
      ],
    });

void main() {
  testWidgets('revelar tudo: cascata termina com tudo visível', (t) async {
    await t.pumpWidget(montar(PaginaDeConteudo(pagina: _pagina())));
    await t.pump(const Duration(milliseconds: 100));
    final op = t.widget<Opacity>(find.ancestor(of: find.textContaining('terceiro', findRichText: true), matching: find.byType(Opacity)).first);
    expect(op.opacity, lessThan(.5));
    await t.pump(const Duration(seconds: 2));
    expect(find.textContaining('terceiro', findRichText: true), findsOneWidget);
    final fim = t.widget<Opacity>(find.ancestor(of: find.textContaining('terceiro', findRichText: true), matching: find.byType(Opacity)).first);
    expect(fim.opacity, 1);
  });

  testWidgets('revelar bloco: título + 1º bloco, toque revela; título segue junto', (t) async {
    final ctl = ControladorDePagina();
    var acabou = false;
    await t.pumpWidget(montar(PaginaDeConteudo(pagina: _pagina(revelar: 'bloco'), controlador: ctl, aoMostrarTudo: () => acabou = true)));
    await t.pump();
    expect(find.textContaining('primeiro', findRichText: true), findsOneWidget);
    expect(find.textContaining('segundo', findRichText: true), findsNothing);
    expect(find.text('toque para continuar'), findsOneWidget);
    await t.tap(find.text('toque para continuar'));
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('segundo', findRichText: true), findsOneWidget);
    expect(ctl.proximo(), isTrue);
    await t.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('E agora?', findRichText: true), findsOneWidget);
    expect(find.textContaining('terceiro', findRichText: true), findsOneWidget);
    expect(acabou, isTrue);
    expect(ctl.temMais, isFalse);
    expect(find.text('toque para continuar'), findsNothing);
  });

  testWidgets('página já vista abre inteira', (t) async {
    final estado = EstadoDaLicao(paginasVistas: {'p1'});
    await t.pumpWidget(montar(PaginaDeConteudo(pagina: _pagina(revelar: 'bloco')), estado: estado));
    await t.pump();
    expect(find.textContaining('terceiro', findRichText: true), findsOneWidget);
  });

  for (final fundo in Pagina.fundos) {
    for (final escuro in [false, true]) {
      testWidgets('fundo $fundo (${escuro ? 'escuro' : 'claro'})', (t) async {
        final p = Pagina.deJson({..._pagina(fundo: fundo).toJson(), 'cor': '#8A53FF'});
        await t.pumpWidget(montar(PaginaDeConteudo(pagina: p), escuro: escuro));
        await t.pump(const Duration(seconds: 2));
        semErros(t, fundo);
        expect(find.byType(FundoDaPagina), findsOneWidget);
      });
    }
  }

  testWidgets('páginas da lição da pizza desenham (blocos futuros viram aviso)', (t) async {
    final l = Licao.deJson(lerFixture('pizza-escondida-v2.json'));
    for (final escuro in [false, true]) {
      for (final p in l.paginas) {
        await t.pumpWidget(montar(PaginaDeConteudo(key: ValueKey('${p.id}$escuro'), pagina: p), escuro: escuro, tamanho: const Size(390, 844)));
        await t.pump(const Duration(seconds: 2));
        semErros(t, '${p.id} ${escuro ? 'escuro' : 'claro'}');
      }
    }
  });
}
