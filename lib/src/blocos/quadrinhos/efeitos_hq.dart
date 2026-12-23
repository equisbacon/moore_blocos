import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../comum/rascunho.dart';
import '../../tema/fontes.dart';
import 'balao_layout.dart' show tintaDoBalao;

/// Efeitos de quadrinho que o pacote desenha.
const efeitosDeHQ = ['ono', 'zz', 'suor', 'brilho', 'exclamacao', 'interrogacao', 'raios', 'vibra'];

/// Um efeito já posicionado no quadro (unidades do quadro).
class EfeitoPosto {
  const EfeitoPosto(this.tipo, this.x, this.y, {this.texto, this.tam = 1, this.giro = 0, this.cor});
  final String tipo;
  final double x, y;
  final String? texto;
  final double tam, giro;
  final Color? cor;
}

void _ono(Canvas c, String t, Offset o, double sz, double giro, Color cor, {double traco = .16}) {
  final base = FonteBloco.hq.estilo(tamanho: sz / FonteBloco.hq.escala).copyWith(letterSpacing: 1, height: 1);
  final contorno = TextPainter(
    text: TextSpan(text: t, style: base.copyWith(foreground: Paint()..style = PaintingStyle.stroke..strokeWidth = sz * traco..strokeJoin = StrokeJoin.round..color = tintaDoBalao)),
    textDirection: TextDirection.ltr,
  )..layout();
  final cheio = TextPainter(text: TextSpan(text: t, style: base.copyWith(color: cor)), textDirection: TextDirection.ltr)..layout();
  c.save();
  c.translate(o.dx, o.dy);
  c.rotate(giro * math.pi / 180);
  final p = Offset(-cheio.width / 2, -cheio.height / 2);
  contorno.paint(c, p);
  cheio.paint(c, p);
  c.restore();
}

void _raios(Canvas c, Offset o, double r1, double r2, int n, double a0, double a1, {double larg = 2.4}) {
  final p = Path();
  for (var i = 0; i < n; i++) {
    final a = (a0 + (a1 - a0) * (n > 1 ? i / (n - 1) : 0)) * math.pi / 180;
    p
      ..moveTo(o.dx + r1 * math.cos(a), o.dy + r1 * math.sin(a))
      ..lineTo(o.dx + r2 * math.cos(a), o.dy + r2 * math.sin(a));
  }
  c.drawPath(tremer(p, amp: .4, semente: 3, passo: 4), Paint()..color = tintaDoBalao..style = PaintingStyle.stroke..strokeWidth = larg..strokeCap = StrokeCap.round);
}

/// Desenha os efeitos de um quadro, em unidades do quadro.
class PintorDeEfeitos extends CustomPainter {
  PintorDeEfeitos(this.efeitos);
  final List<EfeitoPosto> efeitos;

  @override
  void paint(Canvas c, Size size) {
    final ink = Paint()..color = tintaDoBalao..style = PaintingStyle.stroke..strokeJoin = StrokeJoin.round..strokeCap = StrokeCap.round;
    for (final e in efeitos) {
      final o = Offset(e.x, e.y);
      switch (e.tipo) {
        case 'ono':
          _ono(c, e.texto ?? 'POW!', o, 30 * e.tam, e.giro, e.cor ?? const Color(0xFFF1C24A));
        case 'exclamacao':
          _ono(c, '!', o, 30 * e.tam, e.giro == 0 ? -8 : e.giro, e.cor ?? const Color(0xFFF04242));
        case 'interrogacao':
          _ono(c, '?', o, 28 * e.tam, e.giro == 0 ? 10 : e.giro, e.cor ?? const Color(0xFFFFFFFF));
        case 'zz':
          for (var i = 0; i < 3; i++) {
            _ono(c, i == 2 ? 'Z' : 'z', o + Offset(i * 9.0, -i * 12.0), (12 + i * 4) * e.tam, 0, const Color(0xFFFFFFFF), traco: .2);
          }
        case 'suor':
          final s = e.tam;
          final p = Path()
            ..moveTo(o.dx, o.dy)
            ..relativeCubicTo(-5 * s, 8 * s, -6 * s, 12 * s, 0, 14 * s)
            ..relativeCubicTo(6 * s, -2 * s, 5 * s, -6 * s, 0, -14 * s)
            ..close();
          c.drawPath(p, Paint()..color = const Color(0xFF9CC8FF));
          c.drawPath(p, ink..strokeWidth = 1.6);
        case 'brilho':
          final r = 7 * e.tam;
          final p = Path()
            ..moveTo(o.dx, o.dy - r)
            ..quadraticBezierTo(o.dx, o.dy, o.dx + r, o.dy)
            ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy + r)
            ..quadraticBezierTo(o.dx, o.dy, o.dx - r, o.dy)
            ..quadraticBezierTo(o.dx, o.dy, o.dx, o.dy - r)
            ..close();
          c.drawPath(p, Paint()..color = e.cor ?? const Color(0xFFF1C24A));
          c.drawPath(p, ink..strokeWidth = 1.4);
        case 'raios':
          _raios(c, o, 40 * e.tam, 54 * e.tam, 7, -150, -30);
        case 'vibra':
          final h = 18 * e.tam;
          final p = Path()
            ..moveTo(o.dx - 36, o.dy - h / 2)
            ..relativeLineTo(-5, h / 3)
            ..relativeLineTo(5, h / 3)
            ..relativeLineTo(-5, h / 3)
            ..moveTo(o.dx + 36, o.dy - h / 2)
            ..relativeLineTo(5, h / 3)
            ..relativeLineTo(-5, h / 3)
            ..relativeLineTo(5, h / 3);
          c.drawPath(p, ink..strokeWidth = 2);
      }
    }
  }

  @override
  bool shouldRepaint(PintorDeEfeitos o) => o.efeitos != efeitos;
}
