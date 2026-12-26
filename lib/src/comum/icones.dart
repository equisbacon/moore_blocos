import 'dart:math' as math;

import 'package:flutter/widgets.dart';

/// Ícones de reprodução desenhados (o navegador troca ▶ e ↺ por emoji).
enum TipoDeIcone {
  play,
  pausa,
  repetir,
  setas,
  chevron,
  olho,
  arrastar,
  // Redes e chat (0.7).
  comentario,
  repostar,
  coracao,
  coracaoCheio,
  visualizacoes,
  compartilhar,
  verificado,
  mais,
  enviar,
  salvar,
  salvoCheio,
  chevEsq,
  chevDir,
  enquete,
  // Páginas (0.9).
  joinha,
  chevCima,
}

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
      case TipoDeIcone.comentario:
        final p = Path()
          ..moveTo(w * .22, h * .16)
          ..lineTo(w * .78, h * .16)
          ..quadraticBezierTo(w * .92, h * .16, w * .92, h * .3)
          ..lineTo(w * .92, h * .54)
          ..quadraticBezierTo(w * .92, h * .68, w * .78, h * .68)
          ..lineTo(w * .5, h * .68)
          ..lineTo(w * .3, h * .88)
          ..lineTo(w * .3, h * .68)
          ..lineTo(w * .22, h * .68)
          ..quadraticBezierTo(w * .08, h * .68, w * .08, h * .54)
          ..lineTo(w * .08, h * .3)
          ..quadraticBezierTo(w * .08, h * .16, w * .22, h * .16)
          ..close();
        canvas.drawPath(p, traco..strokeWidth = w * .09);
      case TipoDeIcone.repostar:
        traco.strokeWidth = w * .09;
        canvas.drawPath(Path()..moveTo(w * .16, h * .6)..lineTo(w * .16, h * .4)..quadraticBezierTo(w * .16, h * .28, w * .28, h * .28)..lineTo(w * .78, h * .28), traco);
        canvas.drawPath(Path()..moveTo(w * .66, h * .14)..lineTo(w * .8, h * .28)..lineTo(w * .66, h * .42), traco);
        canvas.drawPath(Path()..moveTo(w * .84, h * .4)..lineTo(w * .84, h * .6)..quadraticBezierTo(w * .84, h * .72, w * .72, h * .72)..lineTo(w * .22, h * .72), traco);
        canvas.drawPath(Path()..moveTo(w * .34, h * .58)..lineTo(w * .2, h * .72)..lineTo(w * .34, h * .86), traco);
      case TipoDeIcone.coracao || TipoDeIcone.coracaoCheio:
        final c = Path()
          ..moveTo(w * .5, h * .86)
          ..cubicTo(w * .12, h * .6, w * .06, h * .4, w * .1, h * .3)
          ..cubicTo(w * .16, h * .12, w * .4, h * .12, w * .5, h * .32)
          ..cubicTo(w * .6, h * .12, w * .84, h * .12, w * .9, h * .3)
          ..cubicTo(w * .94, h * .4, w * .88, h * .6, w * .5, h * .86)
          ..close();
        if (tipo == TipoDeIcone.coracaoCheio) canvas.drawPath(c, cheio);
        canvas.drawPath(c, traco..strokeWidth = w * .09);
      case TipoDeIcone.visualizacoes:
        traco.strokeWidth = w * .11;
        canvas.drawLine(Offset(w * .22, h * .82), Offset(w * .22, h * .5), traco);
        canvas.drawLine(Offset(w * .5, h * .82), Offset(w * .5, h * .18), traco);
        canvas.drawLine(Offset(w * .78, h * .82), Offset(w * .78, h * .38), traco);
      case TipoDeIcone.compartilhar:
        traco.strokeWidth = w * .09;
        canvas.drawLine(Offset(w * .5, h * .64), Offset(w * .5, h * .12), traco);
        canvas.drawPath(Path()..moveTo(w * .34, h * .28)..lineTo(w * .5, h * .12)..lineTo(w * .66, h * .28), traco);
        canvas.drawPath(Path()..moveTo(w * .3, h * .4)..lineTo(w * .2, h * .4)..lineTo(w * .2, h * .88)..lineTo(w * .8, h * .88)..lineTo(w * .8, h * .4)..lineTo(w * .7, h * .4), traco);
      case TipoDeIcone.verificado:
        canvas.drawPath(Path()..moveTo(w * .2, h * .54)..lineTo(w * .42, h * .74)..lineTo(w * .8, h * .3), traco..strokeWidth = w * .17);
      case TipoDeIcone.mais:
        for (final x in [.2, .5, .8]) {
          canvas.drawCircle(Offset(w * x, h * .5), w * .075, cheio);
        }
      case TipoDeIcone.enviar:
        final a = Path()
          ..moveTo(w * .1, h * .46)
          ..lineTo(w * .92, h * .1)
          ..lineTo(w * .68, h * .9)
          ..lineTo(w * .48, h * .58)
          ..close();
        canvas.drawPath(a, traco..strokeWidth = w * .08);
        canvas.drawLine(Offset(w * .48, h * .58), Offset(w * .92, h * .1), traco);
      case TipoDeIcone.salvar || TipoDeIcone.salvoCheio:
        final b = Path()
          ..moveTo(w * .26, h * .12)
          ..lineTo(w * .74, h * .12)
          ..lineTo(w * .74, h * .9)
          ..lineTo(w * .5, h * .68)
          ..lineTo(w * .26, h * .9)
          ..close();
        if (tipo == TipoDeIcone.salvoCheio) canvas.drawPath(b, cheio);
        canvas.drawPath(b, traco..strokeWidth = w * .09);
      case TipoDeIcone.chevEsq:
        canvas.drawPath(Path()..moveTo(w * .62, h * .2)..lineTo(w * .32, h * .5)..lineTo(w * .62, h * .8), traco..strokeWidth = w * .14);
      case TipoDeIcone.chevDir:
        canvas.drawPath(Path()..moveTo(w * .38, h * .2)..lineTo(w * .68, h * .5)..lineTo(w * .38, h * .8), traco..strokeWidth = w * .14);
      case TipoDeIcone.enquete:
        traco.strokeWidth = w * .12;
        canvas.drawLine(Offset(w * .16, h * .24), Offset(w * .84, h * .24), traco);
        canvas.drawLine(Offset(w * .16, h * .5), Offset(w * .62, h * .5), traco);
        canvas.drawLine(Offset(w * .16, h * .76), Offset(w * .74, h * .76), traco);
      case TipoDeIcone.chevCima:
        canvas.drawPath(Path()..moveTo(w * .2, h * .64)..lineTo(w * .5, h * .34)..lineTo(w * .8, h * .64), traco..strokeWidth = w * .14);
      case TipoDeIcone.joinha:
        // Mão fechada com o polegar para cima.
        final mao = Path()
          ..moveTo(w * .08, h * .46)
          ..lineTo(w * .26, h * .46)
          ..lineTo(w * .26, h * .88)
          ..lineTo(w * .08, h * .88)
          ..close();
        final dedo = Path()
          ..moveTo(w * .26, h * .5)
          ..lineTo(w * .4, h * .5)
          ..cubicTo(w * .52, h * .34, w * .5, h * .2, w * .56, h * .12)
          ..cubicTo(w * .72, h * .12, w * .74, h * .3, w * .66, h * .46)
          ..lineTo(w * .86, h * .46)
          ..cubicTo(w * .96, h * .46, w * .96, h * .56, w * .9, h * .64)
          ..cubicTo(w * .94, h * .72, w * .9, h * .8, w * .84, h * .82)
          ..cubicTo(w * .84, h * .9, w * .8, h * .92, w * .72, h * .92)
          ..lineTo(w * .26, h * .88);
        canvas.drawPath(mao, traco..strokeWidth = w * .09);
        canvas.drawPath(dedo, traco..strokeWidth = w * .09);
      case TipoDeIcone.setas:
        canvas.drawPath(Path()..moveTo(w * .36, h * .26)..lineTo(w * .12, h * .5)..lineTo(w * .36, h * .74), traco);
        canvas.drawPath(Path()..moveTo(w * .64, h * .26)..lineTo(w * .88, h * .5)..lineTo(w * .64, h * .74), traco);
    }
  }

  @override
  bool shouldRepaint(_PintorDeIcone o) => o.tipo != tipo || o.cor != cor;
}
