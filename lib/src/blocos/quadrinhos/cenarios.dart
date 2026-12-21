import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Nomes de cenário que o pacote desenha. Outro nome vira o cenário neutro.
const cenariosDeHQ = ['sala', 'cozinha', 'quarto', 'rua', 'escola', 'laboratorio', 'noite', 'almofada', 'foco', 'neutro'];

/// Cenário simples de quadrinho: parede, chão e poucos objetos, em cores
/// suaves para os personagens aparecerem.
class CenarioHQ extends StatelessWidget {
  const CenarioHQ({super.key, required this.nome, required this.escuro});
  final String nome;
  final bool escuro;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _PintorDoCenario(cenariosDeHQ.contains(nome) ? nome : 'neutro', escuro), size: Size.infinite);
}

class _PintorDoCenario extends CustomPainter {
  _PintorDoCenario(this.nome, this.escuro);
  final String nome;
  final bool escuro;

  Color _m(Color c) => escuro ? Color.lerp(c, const Color(0xFF14131B), .62)! : c;

  @override
  void paint(Canvas canvas, Size s) {
    final w = s.width, h = s.height;
    Paint p(Color c) => Paint()..color = _m(c);
    final chaoY = h * .78;
    void fundo(Color parede, Color chao) {
      canvas.drawRect(Offset.zero & s, p(parede));
      canvas.drawRect(Rect.fromLTWH(0, chaoY, w, h - chaoY), p(chao));
      canvas.drawLine(Offset(0, chaoY), Offset(w, chaoY), Paint()..color = _m(const Color(0xFF000000)).withValues(alpha: .18)..strokeWidth = 2);
    }

    void janela(double x, double y, double lw, double lh, Color ceu) {
      final r = Rect.fromLTWH(x, y, lw, lh);
      canvas.drawRect(r, p(ceu));
      final b = Paint()
        ..color = _m(const Color(0xFFFFFFFF))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4;
      canvas.drawRect(r, b);
      canvas.drawLine(r.topCenter, r.bottomCenter, b);
      canvas.drawLine(r.centerLeft, r.centerRight, b);
    }

    switch (nome) {
      case 'sala':
        fundo(const Color(0xFFFCE9D6), const Color(0xFFE3C49E));
        janela(w * .08, h * .12, w * .24, h * .34, const Color(0xFFBDE4F7));
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * .52, chaoY - h * .16, w * .42, h * .2), const Radius.circular(10)), p(const Color(0xFFB9A4F0)));
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * .5, chaoY - h * .27, w * .08, h * .3), const Radius.circular(8)), p(const Color(0xFFA48CE6)));
      case 'cozinha':
        fundo(const Color(0xFFE6F4EA), const Color(0xFFD9D2C3));
        canvas.drawRect(Rect.fromLTWH(w * .06, h * .1, w * .34, h * .16), p(const Color(0xFFC9E3D2)));
        canvas.drawRect(Rect.fromLTWH(w * .55, chaoY - h * .24, w * .38, h * .26), p(const Color(0xFFF4F1EA)));
        canvas.drawCircle(Offset(w * .64, chaoY - h * .11), h * .05, Paint()..color = _m(const Color(0xFFB8B3A8))..style = PaintingStyle.stroke..strokeWidth = 3);
      case 'quarto':
        fundo(const Color(0xFFE9E4FA), const Color(0xFFD7C9B4));
        janela(w * .6, h * .12, w * .26, h * .3, const Color(0xFFCFE8FA));
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * .04, chaoY - h * .13, w * .4, h * .17), const Radius.circular(8)), p(const Color(0xFFF2A6B8)));
      case 'rua':
        canvas.drawRect(Offset.zero & s, p(const Color(0xFFCDEBFA)));
        canvas.drawRect(Rect.fromLTWH(0, chaoY, w, h - chaoY), p(const Color(0xFF9AA0AA)));
        for (var i = 0; i < 4; i++) {
          final bx = w * (.02 + i * .26), bh = h * (.3 + .12 * ((i * 5) % 3));
          canvas.drawRect(Rect.fromLTWH(bx, chaoY - bh, w * .22, bh), p([const Color(0xFFF2C9A0), const Color(0xFFD9B8F0), const Color(0xFFF0E0A0), const Color(0xFFA9D9C0)][i]));
        }
        canvas.drawLine(Offset(0, chaoY + (h - chaoY) / 2), Offset(w, chaoY + (h - chaoY) / 2), Paint()..color = _m(const Color(0xFFFFFFFF))..strokeWidth = 3);
      case 'escola':
        fundo(const Color(0xFFEFF3D8), const Color(0xFFC9B48A));
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * .1, h * .1, w * .8, h * .38), const Radius.circular(6)), p(const Color(0xFF2F5D50)));
        canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(w * .1, h * .1, w * .8, h * .38), const Radius.circular(6)), Paint()..color = _m(const Color(0xFFB98A55))..style = PaintingStyle.stroke..strokeWidth = 5);
      case 'laboratorio':
        fundo(const Color(0xFFE6F1F4), const Color(0xFFBFC9CF));
        canvas.drawRect(Rect.fromLTWH(w * .05, chaoY - h * .22, w * .9, h * .04), p(const Color(0xFF8B7355)));
        for (var i = 0; i < 3; i++) {
          final x = w * (.12 + i * .13);
          canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(x, chaoY - h * .38, w * .06, h * .16), const Radius.circular(8)), p([const Color(0xFF9FE0B5), const Color(0xFFF2A6B8), const Color(0xFFA6C8F2)][i]));
        }
      case 'noite':
        canvas.drawRect(Offset.zero & s, p(const Color(0xFF2A2F5E)));
        canvas.drawRect(Rect.fromLTWH(0, chaoY, w, h - chaoY), p(const Color(0xFF3B3A52)));
        final r = math.Random(4);
        for (var i = 0; i < 18; i++) {
          canvas.drawCircle(Offset(r.nextDouble() * w, r.nextDouble() * chaoY * .8), 1 + r.nextDouble() * 1.6, Paint()..color = const Color(0xFFFFF2B8));
        }
        canvas.drawCircle(Offset(w * .82, h * .2), h * .09, Paint()..color = const Color(0xFFFFF2B8));
      case 'almofada':
        fundo(const Color(0xFFF1EAFB), const Color(0xFFD9CCEE));
        canvas.drawOval(Rect.fromCenter(center: Offset(w * .5, chaoY + h * .04), width: w * .7, height: h * .2), p(const Color(0xFFB9A4F0)));
      case 'foco':
        canvas.drawRect(Offset.zero & s, p(const Color(0xFFFFF4C7)));
        final raios = Paint()..color = _m(const Color(0xFFFFE08A)).withValues(alpha: .55);
        for (var i = 0; i < 16; i += 2) {
          final a0 = i * math.pi / 8, a1 = (i + 1) * math.pi / 8;
          final c = Offset(w / 2, h / 2), r = w + h;
          canvas.drawPath(Path()..moveTo(c.dx, c.dy)..lineTo(c.dx + math.cos(a0) * r, c.dy + math.sin(a0) * r)..lineTo(c.dx + math.cos(a1) * r, c.dy + math.sin(a1) * r)..close(), raios);
        }
      default:
        fundo(const Color(0xFFF4F1EA), const Color(0xFFE5DFD2));
    }
  }

  @override
  bool shouldRepaint(_PintorDoCenario o) => o.nome != nome || o.escuro != escuro;
}
