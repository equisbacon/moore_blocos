import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Ícones de reprodução desenhados (o navegador troca ▶ e ↺ por emoji).
enum TipoDeIcone { play, pausa, repetir, setas, chevron, olho, arrastar }

class IconeDesenhado extends StatelessWidget {
  const IconeDesenhado(this.tipo, {super.key, this.cor = const Color(0xFFFFFFFF), this.tamanho = 20});
  final TipoDeIcone tipo;
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) => SizedBox(width: tamanho, height: tamanho, child: CustomPaint(painter: _PintorDeIcone(tipo, cor)));
}

class _PintorDeIcone extends CustomPainter {
  _PintorDeIcone(this.tipo, this.cor);
  final TipoDeIcone tipo;
  final Color cor;

  @override
  void paint(Canvas canvas, Size s) {
    final cheio = Paint()..color = cor;
    final traco = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = s.width * .13
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final w = s.width, h = s.height;
    switch (tipo) {
      case TipoDeIcone.play:
        final p = Path()
          ..moveTo(w * .26, h * .14)
          ..lineTo(w * .88, h * .5)
          ..lineTo(w * .26, h * .86)
          ..close();
        canvas.drawPath(p, cheio);
        canvas.drawPath(p, traco..strokeWidth = w * .1);
      case TipoDeIcone.pausa:
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * .2, h * .14, w * .2, h * .72), Radius.circular(w * .05)), cheio);
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * .6, h * .14, w * .2, h * .72), Radius.circular(w * .05)), cheio);
      case TipoDeIcone.repetir:
        final r = Rect.fromCenter(center: Offset(w / 2, h / 2), width: w * .66, height: h * .66);
        canvas.drawArc(r, -math.pi / 2 + .5, math.pi * 1.6, false, traco);
        final fim = Offset(w / 2 + math.cos(-math.pi / 2 + .5) * r.width / 2, h / 2 + math.sin(-math.pi / 2 + .5) * r.height / 2);
        canvas.drawPath(Path()..moveTo(fim.dx + w * .02, fim.dy - h * .2)..lineTo(fim.dx, fim.dy)..lineTo(fim.dx + w * .2, fim.dy + h * .04), traco);
      case TipoDeIcone.chevron:
        canvas.drawPath(Path()..moveTo(w * .2, h * .36)..lineTo(w * .5, h * .66)..lineTo(w * .8, h * .36), traco..strokeWidth = w * .14);
      case TipoDeIcone.olho:
        final olho = Path()
          ..moveTo(w * .06, h * .5)
          ..quadraticBezierTo(w * .5, h * .06, w * .94, h * .5)
          ..quadraticBezierTo(w * .5, h * .94, w * .06, h * .5)
          ..close();
        canvas.drawPath(olho, traco..strokeWidth = w * .09);
        canvas.drawCircle(Offset(w * .5, h * .5), w * .16, cheio);
      case TipoDeIcone.arrastar:
        for (final x in [.36, .64]) {
          for (final y in [.22, .5, .78]) {
            canvas.drawCircle(Offset(w * x, h * y), w * .075, cheio);
          }
        }
      case TipoDeIcone.setas:
        canvas.drawPath(Path()..moveTo(w * .36, h * .26)..lineTo(w * .12, h * .5)..lineTo(w * .36, h * .74), traco);
        canvas.drawPath(Path()..moveTo(w * .64, h * .26)..lineTo(w * .88, h * .5)..lineTo(w * .64, h * .74), traco);
    }
  }

  @override
  bool shouldRepaint(_PintorDeIcone o) => o.tipo != tipo || o.cor != cor;
}
