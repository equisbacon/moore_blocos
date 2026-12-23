import 'dart:math' as math;
import 'dart:ui';

/// Desloca cada ponto de [base] pela normal com ruído suave, como um traço
/// feito à mão. O caminho é reamostrado a cada [passo] unidades, então curvas
/// e cantos arredondados seguem o desenho e só o tremido muda. Quinas vivas
/// ficam arredondadas; para polígonos use [tremerPontos].
Path tremer(Path base, {double amp = 1.2, int semente = 1, double passo = 5}) {
  final saida = Path();
  for (final m in base.computeMetrics()) {
    final len = m.length;
    if (len < 1) continue;
    final n = math.max(6, (len / passo).ceil());
    final k1 = math.max(2, (len / 46).round()), k2 = math.max(3, (len / 19).round());
    final f1 = semente * 1.7, f2 = semente * .9 + 2.1;
    final ate = m.isClosed ? n - 1 : n;
    for (var i = 0; i <= ate; i++) {
      final t = m.getTangentForOffset(len * i / n);
      if (t == null) continue;
      final u = 2 * math.pi * i / n;
      final r = (math.sin(u * k1 + f1) * .6 + math.sin(u * k2 + f2) * .4) * amp;
      final p = t.position + Offset(-t.vector.dy, t.vector.dx) * r;
      i == 0 ? saida.moveTo(p.dx, p.dy) : saida.lineTo(p.dx, p.dy);
    }
    if (m.isClosed) saida.close();
  }
  return saida;
}

/// Polígono (ou linha) com os vértices exatos e as arestas tremidas.
Path tremerPontos(List<Offset> pontos, {bool fechado = true, double amp = 1, int semente = 1, double passo = 6}) {
  final saida = Path();
  if (pontos.length < 2) return saida;
  final n = pontos.length;
  final arestas = fechado ? n : n - 1;
  saida.moveTo(pontos[0].dx, pontos[0].dy);
  for (var e = 0; e < arestas; e++) {
    final a = pontos[e], b = pontos[(e + 1) % n];
    final d = b - a;
    final len = d.distance;
    if (len < .01) continue;
    final normal = Offset(-d.dy, d.dx) / len;
    final passos = math.max(1, (len / passo).ceil());
    for (var i = 1; i <= passos; i++) {
      final t = i / passos;
      // Zero nas pontas, para os vértices não saírem do lugar.
      final r = math.sin(t * math.pi) * (math.sin(t * len / 11 + semente * 1.3 + e) * .6 + math.sin(t * len / 5 + semente * .7) * .4) * amp;
      final p = a + d * t + normal * r;
      saida.lineTo(p.dx, p.dy);
    }
  }
  if (fechado) saida.close();
  return saida;
}

/// Quebra o contorno de [base] em traços e vãos (linha tracejada).
Path tracejar(Path base, {double traco = 5, double vao = 4}) {
  final saida = Path();
  for (final m in base.computeMetrics()) {
    var d = 0.0;
    while (d < m.length) {
      saida.addPath(m.extractPath(d, math.min(m.length, d + traco)), Offset.zero);
      d += traco + vao;
    }
  }
  return saida;
}

/// Preenche e contorna [forma] à mão: o preenchimento sai um pouco do contorno
/// (como tinta fora da linha) e o contorno tem duas passadas.
void desenharRascunho(
  Canvas canvas,
  Path forma, {
  Color? preencher,
  Color? tinta,
  double largura = 1.6,
  int semente = 1,
  double amp = .8,
  bool duplo = true,
  Offset desvio = const Offset(.7, .7),
}) {
  if (preencher != null) {
    canvas.drawPath(tremer(forma, amp: amp, semente: semente + 3).shift(desvio), Paint()..color = preencher);
  }
  if (tinta == null) return;
  final lapis = Paint()
    ..style = PaintingStyle.stroke
    ..strokeJoin = StrokeJoin.round
    ..strokeCap = StrokeCap.round;
  canvas.drawPath(tremer(forma, amp: amp, semente: semente), lapis..color = tinta..strokeWidth = largura);
  if (duplo) {
    canvas.drawPath(tremer(forma, amp: amp * 1.2, semente: semente + 11), lapis..color = tinta.withValues(alpha: tinta.a * .5)..strokeWidth = largura * .55);
  }
}
