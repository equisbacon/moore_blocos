import 'package:flutter_test/flutter_test.dart';
import 'package:moore_blocos/moore_blocos.dart';

void main() {
  test('tags, fórmula, variável e entidades', () {
    final n = analisarTexto(r'A <b>gigante</b> tem $\pi r^2$ e custa R\$ 30 &amp; {{palpite}}<br>fim');
    expect(n[0], isA<NoPalavras>());
    expect((n[1] as NoTag).nome, 'b');
    expect((n[3] as NoFormula).tex, r'\pi r^2');
    expect((n[4] as NoPalavras).texto, r' e custa R$ 30 & ');
    expect((n[5] as NoVariavel).nome, 'palpite');
    expect(n[6], isA<NoQuebra>());
    expect(textoPuro(n), 'A gigante tem \\pi r^2 e custa R\$ 30 & …\nfim');
  });

  test('atributos e tags aninhadas', () {
    final n = analisarTexto('<mark data-cor="verde">x <span data-tip=\'Metade do diâmetro.\'>raio</span></mark>');
    final mark = n.single as NoTag;
    expect(mark.atributos['data-cor'], 'verde');
    final span = mark.filhos[1] as NoTag;
    expect(span.atributos['data-tip'], 'Metade do diâmetro.');
  });

  test('tag sem fechar e sinal solto não quebram', () {
    expect(textoPuro(analisarTexto('<b>aberto')), 'aberto');
    expect(textoPuro(analisarTexto('3 < 5 e 7 > 2')), '3 < 5 e 7 > 2');
    expect(textoPuro(analisarTexto(r'só um $ aqui')), r'só um $ aqui');
    expect(tagsDesconhecidas(analisarTexto('<blink>oi</blink><b>x</b>')), {'blink'});
  });

  test('dividir texto preserva as tags', () {
    final (a, d) = dividirTexto(analisarTexto('<b>Era</b> uma vez'), 1);
    expect(textoPuro(a), 'E');
    expect(textoPuro(d), 'ra uma vez');
    expect((d.first as NoTag).nome, 'b');
  });

  test('número no jeito brasileiro', () {
    expect(formatarNumero(2.25), '2,25');
    expect(formatarNumero(1590), '1590');
    expect(formatarNumero(15900), '15.900');
    expect(formatarNumero(3.0), '3');
    expect(formatarNumero(-0.5), '-0,5');
  });
}
