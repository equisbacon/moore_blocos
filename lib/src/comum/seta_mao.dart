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

  // A ponta segue a direção do caminho original, não a da haste tremida:
  // em hastes curtas o tremor entortava o V.
  final limpo = caminho.computeMetrics().first;
  final tremida = haste.computeMetrics().first;
  if (limpo.length < 4 || tremida.length < 4) return;
  final recuo = math.min(limpo.length, 12.0);
  if (pontaNoFim) {
    final a = limpo.getTangentForOffset(limpo.length)!.position, b = limpo.getTangentForOffset(limpo.length - recuo)!.position;
    ponta(tremida.getTangentForOffset(tremida.length)!.position, a - b, semente);
  }
  if (pontaNoInicio) {
    final a = limpo.getTangentForOffset(0)!.position, b = limpo.getTangentForOffset(recuo)!.position;
    ponta(tremida.getTangentForOffset(0)!.position, a - b, semente + 20);
  }
}
