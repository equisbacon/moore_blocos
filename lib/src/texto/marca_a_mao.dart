import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../comum/rascunho.dart';

/// Marca feita à mão sobre um trecho de texto: `circle` (círculo em volta),
/// `strike` (risco) ou `under` (sublinhado ondulado). Vem do atributo
/// `data-rough` do catálogo.
class MarcaAMao extends StatelessWidget {
  const MarcaAMao({super.key, required this.tipo, this.cor, required this.child, this.semente = 7});

  final String tipo;
  final Color? cor;
  final Widget child;
  final int semente;

  @override
  Widget build(BuildContext context) {
    final padrao = tipo == 'under' ? const Color(0xFFF1C24A) : const Color(0xFFF04242);
    final miolo = tipo == 'circle' ? Padding(padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3), child: child) : child;
    return Stack(clipBehavior: Clip.none, children: [
      miolo,
      Positioned.fill(
        child: IgnorePointer(
          child: CustomPaint(painter: _PintorDaMarca(tipo, cor ?? padrao, semente)),
        ),
      ),
    ]);
  }
}

class _PintorDaMarca extends CustomPainter {
  _PintorDaMarca(this.tipo, this.cor, this.semente);
  final String tipo;
  final Color cor;
  final int semente;

  Paint _caneta(double w) => Paint()
    ..color = cor
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    switch (tipo) {
      case 'strike':
        final a = Path()
          ..moveTo(-2, h * .55)
          ..lineTo(w + 3, h * .46);
        final b = Path()
          ..moveTo(1, h * .64)
          ..lineTo(w + 1, h * .56);
        canvas.drawPath(tremer(a, amp: .9, semente: semente), _caneta(2.2));
        canvas.drawPath(tremer(b, amp: .7, semente: semente + 1), _caneta(1.4));
      case 'under':
        final p = Path()
          ..moveTo(2, h - 5)
          ..cubicTo(w * .3, h - 9, w * .6, h - 1, w - 2, h - 6);
        canvas.drawPath(tremer(p, amp: .6, semente: semente), _caneta(3));
      default:
        // Círculo: dá uma volta e meia, a segunda um pouco maior, como quem
        // risca duas vezes.
        final c = Offset(w / 2, h / 2);
        final rx = w / 2 + 3, ry = h / 2 + 2;
        for (var volta = 0; volta < 2; volta++) {
          final k = 1 + volta * .05;
          final ini = -2.2 + volta * .35;
          final p = Path();
          const n = 48;
          for (var i = 0; i <= n; i++) {
            final t = ini + (volta == 0 ? 2 * math.pi * 1.04 : 2 * math.pi * 1.0) * i / n;
            final x = c.dx + rx * k * math.cos(t) * (1 + .02 * math.sin(3 * t + semente));
            final y = c.dy + ry * k * math.sin(t) * (1 + .03 * math.cos(2 * t + semente));
            if (i == 0) {
              p.moveTo(x, y);
            } else {
              p.lineTo(x, y);
            }
          }
          canvas.drawPath(tremer(p, amp: .8, semente: semente + volta), _caneta(volta == 0 ? 2.2 : 1.5));
        }
    }
  }

  @override
  bool shouldRepaint(_PintorDaMarca old) => old.tipo != tipo || old.cor != cor || old.semente != semente;
}
