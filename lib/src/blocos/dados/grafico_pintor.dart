import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../comum/numeros.dart';
import '../../tema/cores_blocos.dart';
import '../../tema/fontes.dart';
import 'grafico_modelo.dart';

/// Aparência do gráfico: limpo (segue o tema), caderno, quadro-negro e xkcd.
class EstiloDoGrafico {
  const EstiloDoGrafico._(this.nome, this.fundo, this.tinta, this.grade, this.superficie, this.paleta, this.fonte, this.fs, this.dicaFundo, this.dicaTexto);

  final String nome;
  final Color? fundo;
  final Color tinta, grade, superficie, dicaFundo, dicaTexto;
  final List<Color> paleta;
  final FonteBloco fonte;

  /// Tamanho nominal do texto (a fonte aplica a própria escala).
  final double fs;

  bool get mao => nome != 'limpo';
  bool get xkcd => nome == 'xkcd';
  bool get caderno => nome == 'caderno';
  bool get quadro => nome == 'quadro';

  factory EstiloDoGrafico.de(String nome, CoresBlocos c) {
    switch (nome) {
      case 'caderno':
        return const EstiloDoGrafico._('caderno', Color(0xFFFDFCF4), Color(0xFF1F2E4A), Color(0x386EA0D2), Color(0xFFFDFCF4), [Color(0xFF2B4C9A), Color(0xFFC0392B), Color(0xFF1E7F4F), Color(0xFF8A53FF), Color(0xFFB8860B), Color(0xFFC2185B)], FonteBloco.caneta, 13.2, Color(0xFF1F2E4A), Color(0xFFFDFCF4));
      case 'quadro':
        return const EstiloDoGrafico._('quadro', Color(0xFF26352C), Color(0xFFF4F4EC), Color(0x33FFFFFF), Color(0xFF26352C), [Color(0xFFFFE38A), Color(0xFF9FE3FF), Color(0xFFFFB5C8), Color(0xFFB8F5CE), Color(0xFFE5DAFF), Color(0xFFFFC999)], FonteBloco.mao, 13.5, Color(0xFFF4F4EC), Color(0xFF26352C));
      case 'xkcd':
        return const EstiloDoGrafico._('xkcd', Color(0xFFFFFFFF), Color(0xFF222222), Color(0x00000000), Color(0xFFFFFFFF), [Color(0xFF2F73D9), Color(0xFFE0452A), Color(0xFF1E7F4F), Color(0xFF8A53FF), Color(0xFFC99200), Color(0xFFD9468F)], FonteBloco.falaReserva, 15, Color(0xFF222222), Color(0xFFFFFFFF));
    }
    return EstiloDoGrafico._(
      'limpo',
      null,
      c.tinta,
      c.linha,
      c.cartao,
      c.escuro
          ? const [Color(0xFFA47CFF), Color(0xFFDE6B22), Color(0xFF00A888), Color(0xFF338CED), Color(0xFFE24D8B), Color(0xFFD28E05)]
          : const [Color(0xFF8A53FF), Color(0xFFD9590B), Color(0xFF00997B), Color(0xFF2F73D9), Color(0xFFD9468F), Color(0xFFB58500)],
      FonteBloco.leitura,
      12.5,
      c.tinta,
      c.fundo,
    );
  }
}

/// Região tocável do gráfico, com a dica que ela mostra.
class AlvoDoGrafico {
  AlvoDoGrafico({required this.linhas, required this.ancora, required this.acerta, this.cx, this.seguePonteiro = false});
  final List<String> linhas;
  final Offset ancora;
  final bool Function(Offset) acerta;

  /// Posição x de uma linha vertical de referência (gráficos de linha).
  final double? cx;
  final bool seguePonteiro;
}

/// Guarda os alvos da última pintura para o gesto consultar.
class AlvosDoGrafico {
  List<AlvoDoGrafico> lista = const [];
}

double alturaDoGrafico(DadosDoGrafico d, double w) {
  final n = d.serieEfetiva.isEmpty ? 0 : d.serieEfetiva.first.pontos.length;
  if (d.pizza || d.tipo == 'radar') return (math.min(300, w * .75)).roundToDouble();
  if (d.tipo == 'barrasH') return math.max(170, n * 34 + 50).toDouble();
  return (math.min(290, w * .62)).roundToDouble();
}

class PintorDoGrafico extends CustomPainter {
  PintorDoGrafico({required this.d, required this.e, required this.alvos, this.selecionado, this.ponteiro});
  final DadosDoGrafico d;
  final EstiloDoGrafico e;
  final AlvosDoGrafico alvos;
  final int? selecionado;
  final Offset? ponteiro;

  @override
  void paint(Canvas canvas, Size size) {
    final r = _Desenho(canvas, size, d, e);
    r.desenhar();
    alvos.lista = r.alvos;
    final i = selecionado;
    if (i != null && i < r.alvos.length) r.dica(r.alvos[i], ponteiro);
  }

  @override
  bool shouldRepaint(PintorDoGrafico o) => o.d != d || o.e != e || o.selecionado != selecionado || o.ponteiro != ponteiro;
}

String _f(num v) => formatarNumero(v);

({double step, double max}) _nice(double max, [int n = 4]) {
  final raw = (max == 0 ? 1 : max) / n;
  final p = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  final f = raw / p;
  final s = (f <= 1 ? 1 : f <= 2 ? 2 : f <= 2.5 ? 2.5 : f <= 5 ? 5 : 10) * p;
  return (step: s, max: s * n);
}

({double lo, double hi, double step}) _nice2(double lo, double hi) {
  final step = _nice(hi - lo == 0 ? 1 : hi - lo).step;
  return (lo: (lo / step).floorToDouble() * step, hi: (hi / step).ceilToDouble() * step, step: step);
}

Offset _polar(double cx, double cy, double r, double a) => Offset(cx + r * math.cos(a), cy + r * math.sin(a));

class _Desenho {
  _Desenho(this.c, this.size, this.d, this.e);
  final Canvas c;
  final Size size;
  final DadosDoGrafico d;
  final EstiloDoGrafico e;
  final alvos = <AlvoDoGrafico>[];
  int _sd = 1;

  double get W => size.width;
  double get H => size.height;
  double get fs => e.fs;
  double get px => e.fs * e.fonte.escala;
  String get u => d.unidade == null ? '' : ' ${d.unidade}';

  // ------------------------------------------------------------ primitivas

  Path _tremer(List<Offset> pts, math.Random r, double amp, {bool fechar = false}) {
    final p = Path();
    if (pts.isEmpty) return p;
    final todos = fechar ? [...pts, pts.first] : pts;
    p.moveTo(todos.first.dx + (r.nextDouble() - .5) * amp, todos.first.dy + (r.nextDouble() - .5) * amp);
    for (var i = 1; i < todos.length; i++) {
      final a = todos[i - 1], b = todos[i];
      final dd = b - a;
      final len = dd.distance;
      final n = math.max(1, (len / 14).round());
      final nx = len == 0 ? 0.0 : -dd.dy / len, ny = len == 0 ? 0.0 : dd.dx / len;
      final arco = (r.nextDouble() - .5) * math.min(3.0, len * .02) * 2;
      for (var k = 1; k <= n; k++) {
        final t = k / n;
        final tr = (r.nextDouble() - .5) * 2 * amp + math.sin(math.pi * t) * arco;
        p.lineTo(a.dx + dd.dx * t + nx * tr, a.dy + dd.dy * t + ny * tr);
      }
    }
    return p;
  }

  Path _reto(List<Offset> pts, {bool fechar = false}) {
    final p = Path()..addPolygon(pts, fechar);
    return p;
  }

  Path _tracejar(Path origem, double traco, double vazio) {
    final out = Path();
    for (final m in origem.computeMetrics()) {
      for (var s = 0.0; s < m.length; s += traco + vazio) {
        out.addPath(m.extractPath(s, math.min(m.length, s + traco)), Offset.zero);
      }
    }
    return out;
  }

  void traco(List<Offset> pts, Color cor, double w, {bool fechar = false, bool plano = false, double? tracejado, double alpha = 1}) {
    final p = Paint()
      ..color = cor.withValues(alpha: alpha)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..strokeWidth = w;
    if (e.mao && !plano) {
      final passadas = e.xkcd ? 1 : 2;
      final amp = e.xkcd ? 1.1 : 1.0;
      for (var k = 0; k < passadas; k++) {
        c.drawPath(_tremer(pts, math.Random(_sd++), amp, fechar: fechar), p..strokeWidth = k == 0 ? w : w * .7);
      }
    } else {
      final path = _reto(pts, fechar: fechar);
      c.drawPath(tracejado == null ? path : _tracejar(path, tracejado, tracejado * .8), p);
    }
  }

  void linha(Offset a, Offset b, Color cor, double w, {bool plano = false, double? tracejado, double alpha = 1}) => traco([a, b], cor, w, plano: plano, tracejado: tracejado, alpha: alpha);

  void _hachurar(Path p, Color cor, double gap) {
    final b = p.getBounds();
    c.save();
    c.clipPath(p);
    final paint = Paint()
      ..color = cor
      ..strokeWidth = 1.4;
    for (var k = -b.height; k < b.width; k += gap) {
      c.drawLine(Offset(b.left + k, b.bottom), Offset(b.left + k + b.height, b.top), paint);
    }
    c.restore();
  }

  void preencher(List<Offset> pts, Color cor, {double alpha = 1, double gap = 5}) {
    final path = e.mao ? _tremer(pts, math.Random(_sd++), e.xkcd ? 1.3 : .9, fechar: true) : _reto(pts, fechar: true);
    path.close();
    if (e.caderno) {
      _hachurar(path, cor.withValues(alpha: .85), gap);
    } else {
      c.drawPath(path, Paint()..color = cor.withValues(alpha: alpha));
    }
  }

  void texto(String s, double x, double y, {String a = 'middle', double? tam, Color? cor, bool negrito = false, double op = 1, double rot = 0}) {
    TextPainter tp(TextStyle st) => TextPainter(text: TextSpan(text: s, style: st), textDirection: TextDirection.ltr, maxLines: 1)..layout();
    final st = e.fonte.estilo(tamanho: tam ?? fs, cor: (cor ?? e.tinta).withValues(alpha: op), peso: negrito ? FontWeight.w700 : null, altura: 1);
    final t = tp(st);
    final base = t.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    final dx = a == 'middle' ? -t.width / 2 : (a == 'end' ? -t.width : 0.0);
    c.save();
    c.translate(x, y);
    if (rot != 0) c.rotate(rot * math.pi / 180);
    if (e.xkcd) {
      final halo = tp(st.copyWith(color: null, foreground: Paint()..style = PaintingStyle.stroke..strokeWidth = 4..strokeJoin = StrokeJoin.round..color = const Color(0xFFFFFFFF)));
      halo.paint(c, Offset(dx, -base));
    }
    t.paint(c, Offset(dx, -base));
    c.restore();
  }

  void retangulo(Rect r, Color cor, List<String> dica, {double raio = 4, bool horizontal = false}) {
    if (r.width <= 0 || r.height <= 0) return;
    if (e.mao) {
      final pts = [r.topLeft, r.topRight, r.bottomRight, r.bottomLeft];
      preencher(pts, cor, alpha: e.xkcd ? .95 : 1);
      traco(pts, e.caderno ? cor : e.tinta, e.xkcd ? 2 : 1.6, fechar: true);
    } else {
      final rr = horizontal
          ? RRect.fromRectAndCorners(r, topRight: Radius.circular(raio), bottomRight: Radius.circular(raio))
          : RRect.fromRectAndCorners(r, topLeft: Radius.circular(raio), topRight: Radius.circular(raio));
      c.drawRRect(rr, Paint()..color = cor);
    }
    alvos.add(AlvoDoGrafico(linhas: dica, ancora: Offset(r.center.dx, r.top), acerta: (p) => r.inflate(3).contains(p)));
  }

  void bolinha(Offset o, double raio, Color cor, [List<String>? dica]) {
    if (e.mao) {
      final pts = [for (var i = 0; i < 12; i++) _polar(o.dx, o.dy, raio, i * math.pi / 6)];
      preencher(pts, cor);
      traco(pts, cor, 1.4, fechar: true);
    } else {
      c.drawCircle(o, raio, Paint()..color = cor);
      c.drawCircle(o, raio, Paint()..color = e.superficie..style = PaintingStyle.stroke..strokeWidth = 2);
    }
    if (dica != null) alvos.add(AlvoDoGrafico(linhas: dica, ancora: o, acerta: (p) => (p - o).distance <= raio + 6));
  }

  List<Offset> _arco(double cx, double cy, double r, double a0, double a1) {
    final n = math.max(2, ((a1 - a0).abs() / (math.pi / 36)).ceil());
    return [for (var i = 0; i <= n; i++) _polar(cx, cy, r, a0 + (a1 - a0) * i / n)];
  }

  // ------------------------------------------------------------ gráficos

  void desenhar() {
    final S = d.serieEfetiva;
    if (S.isEmpty || S.first.pontos.isEmpty) return;
    if (d.pizza) return _pizza(S);
    if (d.tipo == 'radar') return _radar(S);
    _cartesiano(S);
  }

  void _pizza(List<SerieDeGrafico> S) {
    final P = S.first.pontos;
    final tot = P.fold<double>(0, (a, p) => a + p.$2);
    if (tot <= 0) return;
    final r1 = math.min(W * .27, H * .36), r2 = d.tipo == 'rosca' ? r1 * .58 : 0.0;
    final cx = W / 2, cy = H / 2;
    var a = -math.pi / 2;
    for (var i = 0; i < P.length; i++) {
      final v = P[i].$2;
      final a1 = a + v / tot * 2 * math.pi;
      final cor = e.paleta[i % 6];
      final pc = (v / tot * 100).round();
      final pts = [..._arco(cx, cy, r1, a, a1 - .0001), if (r2 > 0) ..._arco(cx, cy, r2, a1 - .0001, a) else Offset(cx, cy)];
      preencher(pts, cor, gap: 6);
      traco(pts, e.nome == 'limpo' ? e.superficie : e.tinta, e.nome == 'limpo' ? 2.5 : (e.xkcd ? 2 : 1.6), fechar: true);
      final a0 = a, a1c = a1;
      alvos.add(AlvoDoGrafico(
        linhas: ['${P[i].$1}: ${_f(v)}$u ($pc%)'],
        ancora: _polar(cx, cy, r1, (a0 + a1c) / 2),
        acerta: (p) {
          final dd = p - Offset(cx, cy);
          if (dd.distance > r1 || dd.distance < r2) return false;
          var ang = math.atan2(dd.dy, dd.dx);
          while (ang < -math.pi / 2) {
            ang += 2 * math.pi;
          }
          return ang >= a0 && ang <= a1c;
        },
      ));
      final m = (a + a1) / 2;
      final dir = math.cos(m) >= 0;
      linha(_polar(cx, cy, r1 + 4, m), _polar(cx, cy, r1 + 14, m), e.tinta, 1, plano: true);
      final l = _polar(cx, cy, r1 + 14, m);
      texto('${P[i].$1} $pc%', l.dx + (dir ? 4 : -4), l.dy + 4, a: dir ? 'start' : 'end');
      a = a1;
    }
    if (d.tipo == 'rosca') texto(d.centro ?? _f(tot), cx, cy + (px > 14 ? 6 : 4), tam: fs + 5, negrito: true);
  }

  void _radar(List<SerieDeGrafico> S) {
    final P = S.first.pontos;
    final n = P.length;
    if (n < 3) return;
    final cx = W / 2, cy = H / 2 + 6;
    final r1 = math.min(W * .28, H * .36);
    final todos = S.expand((s) => s.pontos.map((p) => p.$2));
    final mx = d.max ?? _nice(todos.reduce(math.max)).max;
    final grade = e.grade == const Color(0x00000000) ? const Color(0x33000000) : e.grade;
    for (var r = 1; r <= 4; r++) {
      traco([for (var i = 0; i < n; i++) _polar(cx, cy, r1 * r / 4, -math.pi / 2 + i * 2 * math.pi / n)], grade, 1.2, fechar: true, plano: !e.xkcd);
    }
    for (var i = 0; i < n; i++) {
      final a = -math.pi / 2 + i * 2 * math.pi / n;
      linha(Offset(cx, cy), _polar(cx, cy, r1, a), grade, 1.2, plano: !e.xkcd);
      final l = _polar(cx, cy, r1 + 16, a);
      texto('${P[i].$1}', l.dx, l.dy + 4, a: math.cos(a).abs() < .2 ? 'middle' : (math.cos(a) > 0 ? 'start' : 'end'));
    }
    for (var si = 0; si < S.length; si++) {
      final pts = [for (var i = 0; i < S[si].pontos.length; i++) _polar(cx, cy, r1 * math.min(1, S[si].pontos[i].$2 / mx), -math.pi / 2 + i * 2 * math.pi / n)];
      final cor = e.paleta[si % 6];
      if (e.caderno) {
        preencher(pts, cor, gap: 6);
      } else {
        preencher(pts, cor, alpha: .18);
      }
      traco(pts, cor, 2.2, fechar: true);
      for (var i = 0; i < pts.length; i++) {
        bolinha(pts[i], 4, cor, ['${S[si].nome}: ${S[si].pontos[i].$1} = ${_f(S[si].pontos[i].$2)}']);
      }
    }
  }

  void _cartesiano(List<SerieDeGrafico> S) {
    final t0 = d.tipo;
    final cat = const ['barras', 'barrasH', 'empilhadas', 'histograma'].contains(t0);
    final stk = t0 == 'empilhadas', isH = t0 == 'barrasH';
    final n = S.first.pontos.length;
    final xCat = !cat && t0 != 'dispersao' && S.any((s) => s.pontos.any((p) => p.$1 is! num));
    final indexado = cat || xCat;
    final grade = e.grade;
    final ink = e.tinta;

    String rotulo(Object x) => x is num ? _f(x) : '$x';
    final labW = isH ? math.min(130.0, S.first.pontos.fold<int>(0, (m, p) => math.max(m, '${p.$1}'.length)) * px * .52 + 14) : 0.0;

    final vals = [for (final s in S) for (final p in s.pontos) p.$2];
    final yMax0 = stk ? [for (var i = 0; i < n; i++) S.fold<double>(0, (a, s) => a + (i < s.pontos.length ? s.pontos[i].$2 : 0))].reduce(math.max) : vals.reduce(math.max);
    final yMin0 = vals.reduce(math.min);
    double yLo = 0, yHi, ys;
    if (t0 == 'dispersao' || !d.inicioEmZero || yMin0 < 0) {
      final q = _nice2(math.min(yMin0, d.inicioEmZero && t0 != 'dispersao' ? 0 : yMin0), yMax0);
      yLo = q.lo;
      yHi = q.hi;
      ys = q.step;
    } else {
      final q = _nice(yMax0);
      yHi = q.max;
      ys = q.step;
    }
    double medir(String t) => (TextPainter(text: TextSpan(text: t, style: e.fonte.estilo(tamanho: fs, altura: 1)), textDirection: TextDirection.ltr)..layout()).width;
    var largRotulos = 0.0;
    if (!isH) {
      for (var v = yLo; v <= yHi + 1e-9; v += ys) {
        largRotulos = math.max(largRotulos, medir(_f(v)));
      }
    }
    final L = isH ? labW + 10 : largRotulos + 16 + (d.eixoY != null ? px + 8 : 0);
    const topo = 16.0, dir = 24.0;
    final B = d.eixoX != null ? 44.0 : 30.0;
    final iw = W - L - dir, ih = H - topo - B;
    if (iw <= 10 || ih <= 10) return;
    double xLo = 0, xHi = 1, xs = 1;
    double xNum(Object x, int i) => xCat ? i.toDouble() : (x as num).toDouble();
    if (!indexado) {
      final xv = [for (final s in S) for (var i = 0; i < s.pontos.length; i++) xNum(s.pontos[i].$1, i)];
      final q = _nice2(xv.reduce(math.min), xv.reduce(math.max));
      xLo = q.lo;
      xHi = q.hi;
      xs = q.step;
      if (t0 == 'linha' || t0 == 'area') {
        xLo = xv.reduce(math.min);
        xHi = xv.reduce(math.max);
      }
    } else if (xCat) {
      xLo = 0;
      xHi = math.max(1, S.fold<int>(0, (m, s) => math.max(m, s.pontos.length)) - 1).toDouble();
    }
    double X(double v) => cat ? L + (v + .5) * iw / n : L + (v - xLo) / ((xHi - xLo) == 0 ? 1 : xHi - xLo) * iw;
    double Y(double v) => topo + ih - (v - yLo) / ((yHi - yLo) == 0 ? 1 : yHi - yLo) * ih;
    double xh(double v) => L + v / yHi * iw;

    if (isH) {
      for (var v = 0.0; v <= yHi + 1e-9; v += ys) {
        final x = xh(v);
        if (!e.xkcd) linha(Offset(x, topo), Offset(x, topo + ih), grade, 1, plano: true);
        texto(_f(v), x, topo + ih + 17, op: .8);
      }
      linha(Offset(L, topo), Offset(L, topo + ih), ink, 1.5);
      final bh = math.min(24.0, ih / n * .62);
      final P = S.first.pontos;
      for (var i = 0; i < P.length; i++) {
        final cy = topo + (i + .5) * ih / n;
        texto('${P[i].$1}', L - 8, cy + 4, a: 'end');
        retangulo(Rect.fromLTWH(L, cy - bh / 2, xh(P[i].$2) - L, bh), e.paleta[0], ['${P[i].$1}: ${_f(P[i].$2)}$u'], horizontal: true);
        texto(_f(P[i].$2), xh(P[i].$2) + 6, cy + 4, a: 'start', negrito: true);
      }
      if (d.eixoY != null || d.eixoX != null) texto(d.eixoY ?? d.eixoX!, L + iw / 2, H - 4, op: .85);
      return;
    }

    for (var v = yLo; v <= yHi + 1e-9; v += ys) {
      final y = Y(v);
      if (!e.xkcd) linha(Offset(L, y), Offset(L + iw, y), grade, 1, plano: true);
      texto(_f(v), L - 8, y + 4, a: 'end', op: .8);
    }
    linha(Offset(L, topo + ih), Offset(L + iw, topo + ih), ink, e.xkcd ? 2.6 : 1.6);
    if (e.xkcd) linha(Offset(L, topo), Offset(L, topo + ih), ink, 2.2);
    if (!d.inicioEmZero && t0 != 'dispersao') texto('eixo cortado', L + 4, topo + ih - 6, a: 'start', tam: fs - 1.5, op: .7);

    final p0 = S.first.pontos;
    if (t0 == 'dispersao') {
      for (var v = xLo; v <= xHi + 1e-9; v += xs) {
        texto(_f(v), X(v), topo + ih + 18, op: .8);
      }
    } else if (indexado) {
      for (var i = 0; i < p0.length; i++) {
        if (n <= 12 || i % (n / 10).ceil() == 0) texto(rotulo(p0[i].$1), X(i.toDouble()), topo + ih + 18, op: .85, tam: n > 8 ? fs - 1.5 : fs);
      }
    } else {
      for (var i = 0; i < p0.length; i++) {
        if (i % (n / 7).ceil() == 0 || i == n - 1) texto(_f(p0[i].$1 as num), X((p0[i].$1 as num).toDouble()), topo + ih + 18, op: .85);
      }
    }
    if (d.eixoX != null) texto(d.eixoX!, L + iw / 2, H - 4, op: .85);
    if (d.eixoY != null) texto(d.eixoY!, px * .5 + 4, topo + ih / 2, op: .85, rot: -90);

    if (t0 == 'barras' || t0 == 'histograma') {
      final hist = t0 == 'histograma';
      final bw = hist ? iw / n - 2 : math.min(46.0, iw / n * .62);
      for (var i = 0; i < p0.length; i++) {
        final p = p0[i];
        retangulo(Rect.fromLTRB(X(i.toDouble()) - bw / 2, Y(p.$2), X(i.toDouble()) + bw / 2, topo + ih), e.paleta[0], ['${rotulo(p.$1)}: ${_f(p.$2)}$u']);
        if (n <= 10) texto(_f(p.$2), X(i.toDouble()), Y(p.$2) - 6, negrito: true);
      }
    } else if (stk) {
      final bw = math.min(52.0, iw / n * .62);
      for (var i = 0; i < n; i++) {
        var acc = 0.0;
        for (var si = 0; si < S.length; si++) {
          if (i >= S[si].pontos.length) continue;
          final v = S[si].pontos[i].$2;
          final y1 = Y(acc + v), h = Y(acc) - y1 - 2;
          retangulo(Rect.fromLTWH(X(i.toDouble()) - bw / 2, y1, bw, math.max(0, h)), e.paleta[si % 6], ['${rotulo(S[0].pontos[i].$1)} · ${S[si].nome}: ${_f(v)}$u'], raio: si == S.length - 1 ? 4 : 0);
          acc += v;
        }
        texto(_f(acc), X(i.toDouble()), Y(acc) - 6, negrito: true);
      }
    } else if (t0 == 'dispersao') {
      for (var si = 0; si < S.length; si++) {
        final s = S[si];
        final cor = e.paleta[si % 6];
        for (final p in s.pontos) {
          bolinha(Offset(X((p.$1 as num).toDouble()), Y(p.$2)), 5.5, cor, ['${s.nome}: (${_f(p.$1 as num)}, ${_f(p.$2)})']);
        }
        if (d.tendencia && s.pontos.length > 1) {
          final m = s.pontos.length;
          final sx = s.pontos.fold<double>(0, (a, p) => a + (p.$1 as num));
          final sy = s.pontos.fold<double>(0, (a, p) => a + p.$2);
          final sxy = s.pontos.fold<double>(0, (a, p) => a + (p.$1 as num) * p.$2);
          final sxx = s.pontos.fold<double>(0, (a, p) => a + (p.$1 as num) * (p.$1 as num));
          final den = m * sxx - sx * sx;
          if (den != 0) {
            final b = (m * sxy - sx * sy) / den, a0 = (sy - b * sx) / m;
            linha(Offset(X(xLo), Y(a0 + b * xLo)), Offset(X(xHi), Y(a0 + b * xHi)), cor, 2, tracejado: 7, alpha: .85);
          }
        }
      }
    } else {
      // linha e área
      for (var si = 0; si < S.length; si++) {
        final s = S[si];
        final cor = e.paleta[si % 6];
        final pts = [for (var i = 0; i < s.pontos.length; i++) Offset(X(xNum(s.pontos[i].$1, i)), Y(s.pontos[i].$2))];
        final curva = d.suave && pts.length > 2 ? _suavizar(pts) : pts;
        if (t0 == 'area') {
          preencher([...curva, Offset(pts.last.dx, Y(yLo)), Offset(pts.first.dx, Y(yLo))], cor, alpha: e.caderno ? 1 : (e.mao ? .35 : .18), gap: 6);
        }
        traco(curva, cor, 2.5);
        if (d.marcadores || pts.length <= 8) {
          for (final q in pts) {
            bolinha(q, 4, cor);
          }
        }
        if (S.length <= 4 && pts.isNotEmpty) texto(s.nome, pts.last.dx - 4, pts.last.dy - 9, a: 'end', negrito: true);
      }
      final xsU = <double>{
        for (final s in S)
          for (var i = 0; i < s.pontos.length; i++) xNum(s.pontos[i].$1, i),
      }.toList()
        ..sort();
      final passo = iw / math.max(1, xsU.length - 1);
      for (final xv in xsU) {
        final lin = <String>[
          '${d.eixoX ?? 'x'}: ${xCat ? rotulo(_rotuloDeIndice(S, xv.round())) : _f(xv)}',
          for (final s in S)
            for (var i = 0; i < s.pontos.length; i++)
              if (xNum(s.pontos[i].$1, i) == xv) '${s.nome}: ${_f(s.pontos[i].$2)}$u',
        ];
        final cx = X(xv);
        alvos.add(AlvoDoGrafico(linhas: lin, ancora: Offset(cx, topo), cx: cx, seguePonteiro: true, acerta: (p) => p.dx >= cx - passo / 2 && p.dx <= cx + passo / 2 && p.dy >= topo && p.dy <= topo + ih));
      }
    }

    for (final a in d.anotacoes) {
      final double i = indexado ? (a.x is num ? (a.x as num).toDouble() : _indiceDe(S, a.x).toDouble()) : (a.x is num ? (a.x as num).toDouble() : 0.0);
      final pxA = X(i), pyA = Y(a.y);
      final txx = (pxA + a.dx).clamp(46.0, math.max(46.0, W - 46)).toDouble();
      final ty0 = pyA + (a.dy ?? -44);
      texto(a.texto, txx, ty0, negrito: true);
      final double sy = ty0 < pyA ? ty0 + 7 : ty0 - px, sx = txx;
      final cx2 = (sx + pxA) / 2 + (a.curva ?? 16), cy2 = (sy + pyA) / 2;
      final ang = math.atan2(pyA - cy2, pxA - cx2);
      final ex = pxA - math.cos(ang) * 7, ey = pyA - math.sin(ang) * 7;
      final p = Paint()
        ..color = ink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      c.drawPath(Path()..moveTo(sx, sy)..quadraticBezierTo(cx2, cy2, ex, ey), p);
      c.drawPath(
        Path()
          ..moveTo(ex - math.cos(ang - .5) * 9, ey - math.sin(ang - .5) * 9)
          ..lineTo(ex, ey)
          ..lineTo(ex - math.cos(ang + .5) * 9, ey - math.sin(ang + .5) * 9),
        p,
      );
    }
  }

  Object _rotuloDeIndice(List<SerieDeGrafico> S, int i) {
    for (final s in S) {
      if (i < s.pontos.length) return s.pontos[i].$1;
    }
    return i;
  }

  int _indiceDe(List<SerieDeGrafico> S, Object x) {
    final i = S.first.pontos.indexWhere((p) => p.$1 == x);
    return i < 0 ? 0 : i;
  }

  /// Catmull-Rom amostrada: curva suave sem depender de Bézier no tracejado.
  List<Offset> _suavizar(List<Offset> p) {
    final out = <Offset>[];
    for (var i = 0; i < p.length - 1; i++) {
      final p0 = i > 0 ? p[i - 1] : p[i], p1 = p[i], p2 = p[i + 1], p3 = i + 2 < p.length ? p[i + 2] : p2;
      for (var k = 0; k < 8; k++) {
        final t = k / 8;
        final t2 = t * t, t3 = t2 * t;
        double q(double a, double b, double c0, double d0) => .5 * ((2 * b) + (-a + c0) * t + (2 * a - 5 * b + 4 * c0 - d0) * t2 + (-a + 3 * b - 3 * c0 + d0) * t3);
        out.add(Offset(q(p0.dx, p1.dx, p2.dx, p3.dx), q(p0.dy, p1.dy, p2.dy, p3.dy)));
      }
    }
    out.add(p.last);
    return out;
  }

  // ------------------------------------------------------------ dica

  void dica(AlvoDoGrafico a, Offset? ponteiro) {
    if (a.cx != null) {
      final p = Paint()
        ..color = e.tinta.withValues(alpha: .5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1;
      c.drawPath(_tracejar(Path()..moveTo(a.cx!, 16)..lineTo(a.cx!, H - 30), 3, 3), p);
    }
    final st = e.fonte.estilo(tamanho: math.max(12, fs), cor: e.dicaTexto, altura: 1.25);
    final span = TextSpan(children: [
      for (var i = 0; i < a.linhas.length; i++) TextSpan(text: a.linhas[i] + (i < a.linhas.length - 1 ? '\n' : ''), style: a.cx != null && i == 0 ? st.copyWith(fontWeight: FontWeight.w700) : st),
    ]);
    final t = TextPainter(text: span, textDirection: TextDirection.ltr)..layout(maxWidth: W - 16);
    final box = Size(t.width + 16, t.height + 10);
    final ref = a.seguePonteiro && ponteiro != null ? Offset(ponteiro.dx, ponteiro.dy - 6) : a.ancora;
    var x = ref.dx - box.width / 2;
    x = x.clamp(4.0, math.max(4.0, W - box.width - 4));
    var y = ref.dy - box.height - 8;
    if (y < 2) y = ref.dy + 14;
    final r = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, box.width, box.height), const Radius.circular(8));
    c.drawShadow(Path()..addRRect(r), const Color(0xFF000000), 3, false);
    c.drawRRect(r, Paint()..color = e.dicaFundo);
    t.paint(c, Offset(x + 8, y + 5));
  }
}
