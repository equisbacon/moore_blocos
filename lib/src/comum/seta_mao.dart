import 'dart:math' as math;
import 'dart:ui';

import 'rascunho.dart';

/// Desenha uma seta à mão: a haste [caminho] sai tremida (duas passadas de
/// lápis) e a ponta é um "V" de dois traços que acompanha a chegada da haste.
void desenharSetaMao(
  Canvas canvas,
  Path caminho, {
  required Color cor,
  double largura = 3,
  int semente = 1,
  bool pontaNoFim = true,
  bool pontaNoInicio = false,
  bool tracejada = false,
  double tamanhoDaPonta = 13,
}) {
  final haste = tremer(caminho, amp: .7, semente: semente, passo: 5);
  final lapis = Paint()
    ..color = cor
    ..style = PaintingStyle.stroke
    ..strokeWidth = largura
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;
  final desenho = tracejada ? tracejar(haste, traco: 9, vao: 6) : haste;
  canvas.drawPath(desenho, lapis);
  canvas.drawPath(tremer(caminho, amp: .9, semente: semente + 9, passo: 6), Paint()..color = cor.withValues(alpha: cor.a * .45)..style = PaintingStyle.stroke..strokeWidth = largura * .5..strokeCap = StrokeCap.round);

  void ponta(Offset p, Offset dir, int s) {
    final ang = math.atan2(dir.dy, dir.dx);
    const abertura = .52;
    for (final lado in [-1.0, 1.0]) {
      final a = ang + math.pi + lado * abertura;
      final fim = p + Offset(math.cos(a), math.sin(a)) * tamanhoDaPonta;
      canvas.drawPath(tremerPontos([p, fim], fechado: false, amp: .5, semente: s + (lado > 0 ? 1 : 2), passo: 5), lapis);
    }
  }

  for (final m in haste.computeMetrics()) {
    if (m.length < 4) continue;
    if (pontaNoFim) {
      final t = m.getTangentForOffset(m.length)!;
      final antes = m.getTangentForOffset(math.max(0, m.length - 6))!;
      ponta(t.position, t.position - antes.position, semente);
    }
    if (pontaNoInicio) {
      final t = m.getTangentForOffset(0)!;
      final depois = m.getTangentForOffset(math.min(m.length, 6))!;
      ponta(t.position, t.position - depois.position, semente + 20);
    }
    break;
  }
}
