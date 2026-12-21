import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

/// Tipos de balão do catálogo.
const tiposDeBalao = ['fala', 'pensamento', 'grito', 'sussurro', 'eletronico', 'narracao'];

/// Balão de quadrinhos. A cauda aponta para [alvo] (0 a 1, da esquerda para a
/// direita) e some na narração.
class BalaoHQ extends StatelessWidget {
  const BalaoHQ({super.key, required this.texto, this.tipo = 'fala', this.alvo = .5, this.cor, this.escala = 1});

  final String texto;
  final String tipo;
  final double alvo;
  final Color? cor;
  final double escala;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = (DefaultTextStyle.of(context).style.fontSize ?? 17) * escala;
    final t = tiposDeBalao.contains(tipo) ? tipo : 'fala';
    final borda = cor ?? c.tinta;
    Color fundo = c.cartao, tinta = c.tinta;
    TextStyle estilo = FonteBloco.fala.estilo(tamanho: corpo * .95, cor: tinta);
    var cauda = 14.0;
    switch (t) {
      case 'grito':
        estilo = FonteBloco.hq.estilo(tamanho: corpo * 1.25, cor: tinta, altura: 1.1);
        fundo = const Color(0xFFFFF3C4);
      case 'sussurro':
        estilo = FonteBloco.fala.estilo(tamanho: corpo * .8, cor: c.suave, italico: FontStyle.italic);
      case 'eletronico':
        fundo = const Color(0xFF14201A);
        tinta = const Color(0xFF7CFFB2);
        estilo = FonteBloco.sistema.estilo(tamanho: corpo, cor: tinta);
      case 'narracao':
        fundo = c.amarelo.withValues(alpha: .35);
        estilo = FonteBloco.mao.estilo(tamanho: corpo * .85, cor: c.tinta);
        cauda = 0;
    }
    final pad = EdgeInsets.fromLTRB(t == 'grito' ? 20 : 12, t == 'grito' ? 14 : 8, t == 'grito' ? 20 : 12, 8 + cauda);
    return Semantics(
      label: '${t == 'pensamento' ? 'pensa' : 'diz'}: $texto',
      child: CustomPaint(
        painter: _PintorDoBalao(tipo: t, fundo: fundo, borda: t == 'eletronico' ? tinta : borda, alvo: alvo, cauda: cauda),
        child: Padding(
          padding: pad,
          child: ExcludeSemantics(child: TextoRico(texto, estilo: estilo, alinhar: t == 'narracao' ? TextAlign.left : TextAlign.center)),
        ),
      ),
    );
  }
}

class _PintorDoBalao extends CustomPainter {
  _PintorDoBalao({required this.tipo, required this.fundo, required this.borda, required this.alvo, required this.cauda});
  final String tipo;
  final Color fundo, borda;
  final double alvo, cauda;

  @override
  void paint(Canvas canvas, Size size) {
    final corpo = Rect.fromLTWH(0, 0, size.width, size.height - cauda).deflate(2);
    final tinta = Paint()
      ..color = borda
      ..style = PaintingStyle.stroke
      ..strokeWidth = tipo == 'grito' ? 3 : 2.2
      ..strokeJoin = StrokeJoin.round;
    final preenche = Paint()..color = fundo;
    final ponta = Offset((size.width * alvo).clamp(22.0, math.max(22.0, size.width - 22)), size.height - 1);
    if (tipo == 'grito') {
      final p = Path();
      final cx = corpo.center.dx, cy = corpo.center.dy;
      const n = 18;
      for (var i = 0; i < n * 2; i++) {
        final a = i * math.pi / n;
        final fura = i.isEven;
        final rx = corpo.width / 2 * (fura ? 1.0 : .82), ry = corpo.height / 2 * (fura ? 1.0 : .76);
        final q = Offset(cx + math.cos(a) * rx, cy + math.sin(a) * ry);
        i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
      }
      p.close();
      canvas.drawPath(p, preenche);
      canvas.drawPath(p, tinta);
      final cola = Path()
        ..moveTo(ponta.dx - 9, corpo.bottom - 6)
        ..lineTo(ponta.dx, ponta.dy)
        ..lineTo(ponta.dx + 9, corpo.bottom - 6);
      canvas.drawPath(cola, preenche);
      canvas.drawPath(cola, tinta);
      return;
    }
    final raio = Radius.circular(tipo == 'pensamento' ? math.min(30, corpo.height / 2) : tipo == 'eletronico' ? 6 : tipo == 'narracao' ? 4 : 16);
    final rr = RRect.fromRectAndRadius(corpo, raio);
    if (tipo == 'sussurro') {
      final p = Path()..addRRect(rr);
      for (final m in p.computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 12) {
          canvas.drawPath(m.extractPath(d, math.min(m.length, d + 7)), tinta);
        }
      }
      canvas.drawRRect(rr, preenche);
      for (final m in p.computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 12) {
          canvas.drawPath(m.extractPath(d, math.min(m.length, d + 7)), tinta);
        }
      }
    } else {
      canvas.drawRRect(rr, preenche);
      canvas.drawRRect(rr, tinta);
    }
    if (cauda <= 0) return;
    if (tipo == 'pensamento') {
      for (var i = 0; i < 3; i++) {
        final f = (i + 1) / 3.2;
        final o = Offset(corpo.center.dx + (ponta.dx - corpo.center.dx) * f, corpo.bottom + 3 + i * 4.2);
        final r = 5.0 - i * 1.4;
        canvas.drawCircle(o, r, preenche);
        canvas.drawCircle(o, r, tinta);
      }
      return;
    }
    final base = ponta.dx.clamp(corpo.left + 18, math.max(corpo.left + 18, corpo.right - 18));
    final cola = Path()
      ..moveTo(base - 8, corpo.bottom - 1)
      ..lineTo(ponta.dx, ponta.dy)
      ..lineTo(base + 8, corpo.bottom - 1);
    canvas.drawPath(cola, preenche);
    canvas.drawPath(cola, tinta);
    // apaga a linha da borda sob a cauda
    canvas.drawLine(Offset(base - 7, corpo.bottom - 1), Offset(base + 7, corpo.bottom - 1), Paint()..color = fundo..strokeWidth = 3.4);
  }

  @override
  bool shouldRepaint(_PintorDoBalao o) => o.tipo != tipo || o.fundo != fundo || o.borda != borda || o.alvo != alvo || o.cauda != cauda;
}
