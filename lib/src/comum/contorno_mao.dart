import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Contorno de retângulo arredondado com tremido à mão, para caixas grandes.
///
/// O `CaixaRascunho` do motor limita o contorno a 48 pontos; numa imagem
/// de 600 px isso corta os cantos em diagonais. Aqui o contorno é amostrado
/// a cada ~6 px, então os cantos seguem o arco e só o tremido muda.
class ContornoMao extends StatelessWidget {
  const ContornoMao({super.key, required this.cor, this.raio = 22, this.traco = 2, this.semente = 1, this.duplo = true});

  final Color cor;
  final double raio, traco;
  final int semente;
  final bool duplo;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: CustomPaint(
          painter: _PintorContornoMao(cor, raio, traco, semente, duplo),
          child: const SizedBox.expand(),
        ),
      );
}

class _PintorContornoMao extends CustomPainter {
  _PintorContornoMao(this.cor, this.raio, this.traco, this.semente, this.duplo);

  final Color cor;
  final double raio, traco;
  final int semente;
  final bool duplo;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final caixa = (Offset.zero & size).deflate(traco / 2 + 2);
    final base = Path()..addRRect(RRect.fromRectAndRadius(caixa, Radius.circular(math.min(raio, caixa.shortestSide / 2))));
    final passadas = duplo ? 2 : 1;
    for (var p = 0; p < passadas; p++) {
      final lapis = Paint()
        ..color = p == 0 ? cor : cor.withValues(alpha: cor.a * .6)
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round
        ..strokeWidth = p == 0 ? traco : traco * .6;
      for (final m in base.computeMetrics()) {
        final n = math.max(12, (m.length / 6).ceil());
        final fase1 = semente * 1.7 + p * 2.3, fase2 = semente * 0.9 + p * 4.1;
        final out = Path();
        for (var i = 0; i <= n; i++) {
          final d = m.length * (i % n) / n;
          final t = m.getTangentForOffset(d);
          if (t == null) continue;
          // Ruído suave (duas senoides em períodos inteiros do contorno, então fecha).
          final u = 2 * math.pi * (i % n) / n;
          final r = (math.sin(u * 7 + fase1) * .6 + math.sin(u * 13 + fase2) * .4) * 1.4;
          final normal = Offset(-math.sin(t.angle), math.cos(t.angle));
          final pt = t.position + normal * r;
          if (i == 0) {
            out.moveTo(pt.dx, pt.dy);
          } else {
            out.lineTo(pt.dx, pt.dy);
          }
        }
        out.close();
        canvas.drawPath(out, lapis);
      }
    }
  }

  @override
  bool shouldRepaint(_PintorContornoMao o) =>
      o.cor != cor || o.raio != raio || o.traco != traco || o.semente != semente || o.duplo != duplo;
}
