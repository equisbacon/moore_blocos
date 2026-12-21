import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Rascunho;

import '../../comum/moldura.dart';
import '../../comum/pata.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';

class DefDivisor extends DefinicaoDeBloco {
  const DefDivisor();
  @override
  String get tipo => 'divisor';
  @override
  String get nome => 'Divisor';
  @override
  String get grupo => 'Layout';
  @override
  String get descricao => 'Separa trechos da página. Sem estilo, segue o traço do tema (à mão no rascunho, reto no limpo).';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('estilo', TipoDeCampo.opcao, opcoes: ['reto', 'tracejado', 'pontilhado', 'ondulado', 'ziguezague', 'mao', 'patas', 'estrelas'], nota: 'padrão: mao no rascunho, reto no limpo'),
        ParametroDeBloco('cor', TipoDeCampo.cor, nota: 'padrão: cor das linhas da página'),
        ParametroDeBloco('espessura', TipoDeCampo.numero, padrao: 2),
        ParametroDeBloco('largura', TipoDeCampo.medida, padrao: '100%'),
        ParametroDeBloco('espaco', TipoDeCampo.numero, padrao: 16, nota: 'margem acima e abaixo'),
        ParametroDeBloco('tamanho', TipoDeCampo.numero, padrao: 22, nota: 'altura da onda, do zigue-zague e das patas'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) {
    final c = TemaBlocos.coresDe(context);
    return Divisor(
      estilo: lerTexto(b['estilo']),
      cor: c.ler(b['cor']),
      espessura: lerNumero(b['espessura']) ?? 2,
      largura: Medida.ler(b['largura']),
      espaco: lerNumero(b['espaco']) ?? 16,
      tamanho: lerNumero(b['tamanho']) ?? 22,
      semente: sementeDe(b.id),
    );
  }
}

class Divisor extends StatelessWidget {
  const Divisor({super.key, this.estilo, this.cor, this.espessura = 2, this.largura, this.espaco = 16, this.tamanho = 22, this.semente = 1});
  /// Null segue o traço do bloco: `mao` no rascunho, `reto` no limpo.
  final String? estilo;
  final Color? cor;
  final double espessura, espaco, tamanho;
  final Medida? largura;
  final int semente;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final estilo = this.estilo ?? (TracoDoBloco.de(context) ? 'mao' : 'reto');
    final linha = cor ?? (estilo == 'pontilhado' || estilo == 'estrelas' ? c.suave : c.linha);
    Widget w;
    switch (estilo) {
      case 'patas':
        w = Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          for (var i = 0; i < 5; i++)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 9),
              child: Transform.translate(
                offset: Offset(0, i.isEven ? -5 : 5),
                child: Transform.rotate(angle: (i.isEven ? -12 : 12) * math.pi / 180, child: Opacity(opacity: .8, child: Patinha(cor: cor ?? c.verdeTexto, tamanho: tamanho))),
              ),
            ),
        ]);
      case 'estrelas':
        w = Center(child: Text('*   *   *', style: FonteBloco.titulo.estilo(tamanho: tamanho, cor: linha, peso: FontWeight.w700, altura: 1)));
      default:
        final alto = switch (estilo) { 'ondulado' || 'ziguezague' => tamanho * .6, 'mao' => 14.0, _ => math.max(espessura, 4.0) };
        w = CustomPaint(size: Size(double.infinity, alto), painter: _PintaDivisor(estilo, linha, espessura, tamanho, semente));
    }
    if (largura != null) {
      final filho = w;
      w = LayoutBuilder(builder: (context, k) => Center(child: SizedBox(width: largura!.emPx(k.maxWidth), child: filho)));
    }
    return Padding(padding: EdgeInsets.symmetric(vertical: espaco), child: Semantics(label: 'separador', child: w));
  }
}

class _PintaDivisor extends CustomPainter {
  _PintaDivisor(this.estilo, this.cor, this.espessura, this.tamanho, this.semente);
  final String estilo;
  final Color cor;
  final double espessura, tamanho;
  final int semente;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final p = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = espessura
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    switch (estilo) {
      case 'tracejado':
        p.strokeCap = StrokeCap.butt;
        for (var x = 0.0; x < size.width; x += espessura * 5) {
          canvas.drawLine(Offset(x, y), Offset(math.min(size.width, x + espessura * 3), y), p);
        }
      case 'pontilhado':
        for (var x = espessura; x < size.width; x += espessura * 3) {
          canvas.drawCircle(Offset(x, y), espessura, Paint()..color = cor);
        }
      case 'ondulado':
        final a = size.height / 2 - espessura;
        final passo = tamanho;
        final path = Path()..moveTo(0, y);
        for (var x = 0.0; x < size.width; x += 2) {
          path.lineTo(x, y + a * math.sin(x / passo * 2 * math.pi));
        }
        canvas.drawPath(path, p);
      case 'ziguezague':
        final a = size.height / 2 - espessura;
        final passo = tamanho / 2;
        final path = Path()..moveTo(0, y);
        var cima = true;
        for (var x = passo / 2; x <= size.width; x += passo) {
          path.lineTo(x, cima ? y - a : y + a);
          cima = !cima;
        }
        canvas.drawPath(path, p);
      case 'mao':
        final reta = Path()
          ..moveTo(2, y + 1)
          ..lineTo(size.width - 2, y - 1);
        final passadas = Rascunho.riscarVarios(reta, 1, [semente * 7, semente * 7 + 1], amplitude: 1.6);
        canvas.drawPath(passadas[0], p);
        canvas.drawPath(passadas[1], p..strokeWidth = espessura * .6);
      default:
        p.strokeCap = StrokeCap.butt;
        canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_PintaDivisor o) => o.estilo != estilo || o.cor != cor || o.espessura != espessura || o.tamanho != tamanho || o.semente != semente;
}
