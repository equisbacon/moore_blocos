import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../comum/rascunho.dart';
import '../../tema/fontes.dart';

/// Largura do quadro em unidades. Tudo no quadro é desenhado nessa escala e o
/// quadro inteiro é ampliado para a largura da tela.
const double larguraDoQuadro = 240;
const double _fs = 22.5, _lh = 23;
const Color tintaDoBalao = Color(0xFF222222);

/// Tipos de balão do catálogo. Outro nome vira `fala`.
const tiposDeBalao = ['fala', 'pensamento', 'grito', 'sussurro', 'eletronico', 'narracao'];

String tipoDeBalao(String? t, {bool pensa = false}) {
  final n = (t ?? '').toLowerCase().trim();
  if (n.isEmpty) return pensa ? 'pensamento' : 'fala';
  return switch (n) {
    'thought' || 'pensa' => 'pensamento',
    'shout' || 'gritando' => 'grito',
    'whisper' => 'sussurro',
    'phone' || 'eletronica' || 'eletrônico' || 'eletrônica' => 'eletronico',
    'cap' || 'narração' || 'narrador' => 'narracao',
    _ => tiposDeBalao.contains(n) ? n : 'fala',
  };
}

/// Cor clara do balão de cada personagem (regra do catálogo: dá para saber de
/// quem vem a cauda).
Color tintaDoPersonagem(String quem) => switch (quem.toLowerCase()) {
      'fernanda' => const Color(0xFFFFE4DC),
      'matheus' => const Color(0xFFFFF1B8),
      'moore' => const Color(0xFFDDFBE8),
      'entregador' => const Color(0xFFE4E0FF),
      _ => const Color(0xFFFFFFFF),
    };

String textoDoBalao(String s) => s.replaceAll(RegExp(r'<[^>]*>'), '').replaceAll('&nbsp;', ' ').replaceAll('&amp;', '&').trim();

TextStyle estiloDoBalao({double tamanho = _fs, Color cor = tintaDoBalao}) =>
    FonteBloco.fala.estilo(tamanho: tamanho / FonteBloco.fala.escala, cor: cor, altura: 1);

double _largura(String t, TextStyle e) {
  final tp = TextPainter(text: TextSpan(text: t, style: e), textDirection: TextDirection.ltr, maxLines: 1)..layout();
  return tp.width;
}

class _Linha {
  const _Linha(this.t, this.w);
  final String t;
  final double w;
}

class _Oval {
  const _Oval(this.a, this.b, this.linhas);
  final double a, b;
  final List<_Linha> linhas;
}

/// O texto define o balão: procura a elipse de menor área em que as linhas,
/// centradas, cabem acompanhando a curva.
_Oval _ajustarOval(String texto, double maxW, TextStyle e, [int nivel = 0]) {
  final ws = texto.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (ws.isEmpty) return const _Oval(24, 16, []);
  const pad = 4.0;
  final sp = _largura(' ', e);
  final w = [for (final p in ws) _largura(p, e)];
  _Oval? melhor;
  var melhorSc = double.infinity;
  for (var a = 24.0; a <= maxW / 2; a += 2) {
    for (final r in const [2.1, 1.9, 1.7, 1.5, 1.35, 1.2, 1.05]) {
      final b = a / r;
      final n = (b * 1.75 / _lh).floor();
      if (n < 1) continue;
      for (var m = 1; m <= n; m++) {
        final linhas = <_Linha>[];
        var i = 0, ok = true;
        for (var j = 0; j < m; j++) {
          final yc = (-(m - 1) / 2 + j) * _lh, ex = yc.abs() + _lh * .4;
          if (ex >= b) {
            ok = false;
            break;
          }
          final cap = 2 * a * math.sqrt(1 - math.pow(ex / b, 2)) - 2 * pad;
          final atual = <String>[];
          var lw = 0.0;
          while (i < ws.length) {
            final soma = (atual.isNotEmpty ? sp : 0) + w[i];
            if (lw + soma > cap) break;
            atual.add(ws[i]);
            lw += soma;
            i++;
          }
          if (atual.isEmpty) {
            ok = false;
            break;
          }
          linhas.add(_Linha(atual.join(' '), lw));
        }
        if (ok && i == ws.length) {
          final sc = a * b * (1 + (r - 1.5).abs() * .35);
          if (sc < melhorSc) {
            melhorSc = sc;
            melhor = _Oval(a, b, linhas);
          }
          break;
        }
      }
    }
  }
  if (melhor != null) return melhor;
  if (nivel > 12) return _Oval(maxW / 2, maxW / 3, [_Linha(texto, maxW)]);
  return _ajustarOval(texto, maxW + 40, e, nivel + 1);
}

class _Caixa {
  const _Caixa(this.w, this.h, this.linhas);
  final double w, h;
  final List<String> linhas;
}

_Caixa _ajustarCaixa(String texto, double maxW, TextStyle e) {
  final ws = texto.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final linhas = <String>[];
  var atual = '';
  for (final w in ws) {
    final t = atual.isEmpty ? w : '$atual $w';
    if (_largura(t, e) > maxW - 16 && atual.isNotEmpty) {
      linhas.add(atual);
      atual = w;
    } else {
      atual = t;
    }
  }
  if (atual.isNotEmpty) linhas.add(atual);
  final w = linhas.map((l) => _largura(l, e)).fold(0.0, math.max) + 18;
  return _Caixa(w, linhas.length * _lh + 12, linhas);
}

/// Um balão antes e depois do cálculo de posição.
class BalaoDoQuadro {
  BalaoDoQuadro({required this.quem, required this.texto, required this.tipo, this.sai = false, this.bx, this.maxW});
  final String quem, texto, tipo;
  final bool sai;
  final double? bx, maxW;

  List<String> linhas = const [];
  double a = 0, b = 0, bk = 0, cx = 0, subida = 0, alturaDoAtor = 0, ponta0 = 0;
  // Narração (caixa no topo).
  double nx = 8, ny = 8, nw = 0, nh = 0;
  Offset? topoDoAtor;

  bool get narracao => tipo == 'narracao';
}

/// Resultado do cálculo dos balões de um quadro.
class LayoutDosBaloes {
  const LayoutDosBaloes(this.itens, this.altura, this.temSaida);
  final List<BalaoDoQuadro> itens;

  /// Altura mínima que o quadro precisa para caber os balões.
  final double altura;
  final bool temSaida;
}

/// Junta falas seguidas do mesmo personagem, mede o texto, escolhe o lugar de
/// cada balão acima da cabeça de quem fala e empurra os que se tocam.
///
/// [topoDe] devolve o topo da cabeça de [quem] num quadro de altura 1000
/// (a posição horizontal vale para qualquer altura; a vertical só mede a
/// distância até o chão).
LayoutDosBaloes calcularBaloes(List<BalaoDoQuadro> entrada, Offset? Function(String quem) topoDe, {double alturaMinima = 0}) {
  final juntos = <BalaoDoQuadro>[];
  for (final b in entrada) {
    final ult = juntos.isEmpty ? null : juntos.last;
    if (ult != null && ult.quem == b.quem && ult.tipo == b.tipo && !b.narracao) {
      juntos[juntos.length - 1] = BalaoDoQuadro(quem: b.quem, texto: '${ult.texto} ${b.texto}', tipo: b.tipo, sai: ult.sai || b.sai, bx: b.bx ?? ult.bx, maxW: b.maxW ?? ult.maxW);
    } else {
      juntos.add(b);
    }
  }
  final caps = [for (final b in juntos) if (b.narracao) b];
  final falas = [for (final b in juntos) if (!b.narracao) b];
  final fonte = estiloDoBalao();
  var y = 8.0;
  for (final c in caps) {
    final f = _ajustarCaixa(c.texto, larguraDoQuadro - 16, fonte);
    c
      ..linhas = f.linhas
      ..nw = f.w
      ..nh = f.h
      ..ny = y;
    y += f.h + 6;
  }
  final capsBottom = caps.isEmpty ? 0.0 : y;
  final falantes = falas.map((b) => b.quem).toSet().length;
  for (final b in falas) {
    final g = topoDe(b.quem);
    final tam = b.tipo == 'grito' ? _fs + 3 : _fs;
    final e = estiloDoBalao(tamanho: tam);
    final maxW = b.maxW ?? (falantes > 1 ? larguraDoQuadro * .64 : larguraDoQuadro - 24);
    final f = _ajustarOval(b.texto, maxW, e);
    var a = f.a, bb = f.b;
    if (b.tipo == 'sussurro') {
      a += 8;
      bb += 5;
    }
    if (b.tipo == 'grito') {
      a += 6;
      bb += 5;
    }
    final bk = bb * (b.tipo == 'grito' ? 1.25 : b.tipo == 'pensamento' ? 1.1 : 1.03);
    final rh = g == null ? 70.0 : 1000 - g.dy;
    final tl = b.tipo == 'pensamento' ? 36.0 : 26.0;
    final m = b.tipo == 'grito' ? a * .26 + 6 : 6.0;
    final lo = a + m, hi = larguraDoQuadro - a - m;
    b
      ..linhas = [for (final l in f.linhas) l.t]
      ..a = a
      ..b = bb
      ..bk = bk
      ..cx = hi < lo ? larguraDoQuadro / 2 : (b.bx ?? g?.dx ?? larguraDoQuadro / 2).clamp(lo, hi)
      ..alturaDoAtor = rh
      ..topoDoAtor = g
      ..subida = rh + tl + bk;
  }
  bool bate(BalaoDoQuadro p, BalaoDoQuadro q) => math.pow((p.cx - q.cx) / (p.a + q.a + 8), 2) + math.pow((p.subida - q.subida) / (p.bk + q.bk + 8), 2) < 1;
  for (var passo = 0; passo < 6; passo++) {
    for (var i = 0; i < falas.length; i++) {
      for (var j = i + 1; j < falas.length; j++) {
        var n = 0;
        while (bate(falas[i], falas[j]) && n++ < 80) {
          falas[i].subida += 4;
        }
        // Quem fala primeiro e está à direita sobe, para ler da esquerda para a direita.
        if (falas[i].cx >= falas[j].cx - 10 && falas[i].subida < falas[j].subida + 8) falas[i].subida = falas[j].subida + 8;
      }
    }
  }
  var precisa = alturaMinima;
  for (final b in falas) {
    precisa = math.max(precisa, b.subida + b.bk * (b.sai ? .45 : 1) + 8 + capsBottom);
    precisa = math.max(precisa, b.alturaDoAtor + 12);
  }
  return LayoutDosBaloes(juntos, precisa, falas.any((b) => b.sai));
}

// ---------------------------------------------------------------- desenho

Path _caminhoDoCorpo(String tipo, double cx, double cy, double a, double b, int semente) {
  if (tipo == 'grito') {
    const n = 22;
    final pts = <Offset>[];
    for (var i = 0; i < n; i++) {
      final ang = i / n * 2 * math.pi;
      final k = i.isOdd ? 1.02 : 1.24 + ((i * 7) % 5) * .03;
      pts.add(Offset(cx + a * k * math.cos(ang), cy + b * k * math.sin(ang)));
    }
    return tremerPontos(pts, amp: .7, semente: semente);
  }
  if (tipo == 'pensamento') {
    final n = math.max(9, ((a + b) / 9).round());
    final p = <Offset>[
      for (var i = 0; i < n; i++) Offset(cx + a * 1.04 * math.cos(i / n * 2 * math.pi + .2), cy + b * 1.06 * math.sin(i / n * 2 * math.pi + .2)),
    ];
    final path = Path()..moveTo(p[0].dx, p[0].dy);
    for (var i = 0; i < n; i++) {
      final q = p[(i + 1) % n];
      final r = (q - p[i]).distance * .62;
      path.arcToPoint(q, radius: Radius.circular(r));
    }
    path.close();
    return tremer(path, amp: .5, semente: semente, passo: 4);
  }
  return tremer(Path()..addOval(Rect.fromCenter(center: Offset(cx, cy), width: 2 * a, height: 2 * b)), amp: 1, semente: semente);
}

Path _caminhoDaCauda(String tipo, double cx, double cy, double a, double b, Offset ponta, double kk, int semente) {
  final an = math.atan2((ponta.dy - cy) / b, (ponta.dx - cx) / a);
  final len0 = (ponta - Offset(cx, cy)).distance;
  final hw = math.min(20.0, 9 + math.max(0, len0 - b) * .12);
  final d = math.min(.8, hw / ((a + b) / 2));
  Offset e(double t) => Offset(cx + a * kk * math.cos(t), cy + b * kk * math.sin(t));
  final p1 = e(an - d), p2 = e(an + d);
  if (tipo == 'eletronico') {
    final m1 = p1 + (ponta - p1) * .45 + const Offset(6, 0), m2 = p1 + (ponta - p1) * .6 + const Offset(-6, 0);
    return tremerPontos([p1, m1, m2, ponta, m2 + const Offset(7, 2), m1 + const Offset(5, 4), p2], amp: .5, semente: semente, passo: 8);
  }
  final m = (p1 + p2) / 2;
  final dv = ponta - m;
  final l = dv.distance == 0 ? 1.0 : dv.distance;
  final nx = -dv.dy / l, ny = dv.dx / l;
  final k = math.min(9.0, l * .25);
  final c1 = Offset(m.dx + dv.dx * .55 + nx * k, m.dy + dv.dy * .55 + ny * k);
  final c2 = Offset(m.dx + dv.dx * .5 + nx * k * 1.05, m.dy + dv.dy * .5 + ny * k * 1.05);
  final path = Path()
    ..moveTo(p1.dx, p1.dy)
    ..quadraticBezierTo(c1.dx, c1.dy, ponta.dx, ponta.dy)
    ..quadraticBezierTo(c2.dx, c2.dy, p2.dx, p2.dy)
    ..close();
  return tremer(path, amp: .45, semente: semente, passo: 4);
}

void _texto(Canvas canvas, String t, Offset centro, double tamanho, Color cor, {bool esquerda = false}) {
  final base = FonteBloco.fala.estilo(tamanho: tamanho / FonteBloco.fala.escala, altura: 1);
  final traco = TextPainter(
    text: TextSpan(text: t, style: base.copyWith(foreground: Paint()..style = PaintingStyle.stroke..strokeWidth = .55..strokeJoin = StrokeJoin.round..color = cor)),
    textDirection: TextDirection.ltr,
  )..layout();
  final cheio = TextPainter(text: TextSpan(text: t, style: base.copyWith(color: cor)), textDirection: TextDirection.ltr)..layout();
  final o = esquerda ? Offset(centro.dx, centro.dy - cheio.height / 2) : Offset(centro.dx - cheio.width / 2, centro.dy - cheio.height / 2);
  traco.paint(canvas, o);
  cheio.paint(canvas, o);
}

/// Desenha um balão pronto (em unidades do quadro). [ponta] é para onde a
/// cauda aponta (null: sem cauda).
void pintarBalao(
  Canvas canvas, {
  required String tipo,
  required double cx,
  required double cy,
  required double a,
  required double b,
  required List<String> linhas,
  required Color tintura,
  Offset? ponta,
  int semente = 1,
}) {
  const sw = 2.6;
  final ink = Paint()..color = tintaDoBalao..style = PaintingStyle.stroke..strokeWidth = sw * 2..strokeJoin = StrokeJoin.round..strokeCap = StrokeCap.round;
  final inkFino = Paint()..color = tintaDoBalao..style = PaintingStyle.stroke..strokeWidth = sw..strokeJoin = StrokeJoin.round..strokeCap = StrokeCap.round;
  final tinta = Paint()..color = tintura;
  final corpo = _caminhoDoCorpo(tipo, cx, cy, a, b, semente);
  final alvo = ponta ?? Offset(cx, cy + b + 22);
  final fs = tipo == 'grito' ? _fs + 3 : _fs;
  final corTexto = tipo == 'sussurro' ? const Color(0xFF333333) : const Color(0xFF1A1A1A);

  void escreve() {
    final n = linhas.length;
    for (var i = 0; i < n; i++) {
      _texto(canvas, linhas[i], Offset(cx, cy + (i - (n - 1) / 2) * _lh), fs, corTexto);
    }
  }

  void esboco(Path p, int s) {
    // Segunda passada fina, fora do alinhamento: o traço de lápis por cima.
    canvas.drawPath(p.shift(Offset(.5 * (s.isEven ? 1 : -1), .4)), Paint()..color = tintaDoBalao.withValues(alpha: .45)..style = PaintingStyle.stroke..strokeWidth = 1.1);
  }

  if (tipo == 'pensamento') {
    final dx = alvo.dx - cx, dy = alvo.dy - cy;
    final an = math.atan2(dy / b, dx / a);
    final sx = cx + a * 1.1 * math.cos(an), sy = cy + b * 1.12 * math.sin(an);
    const ks = [.28, .58, .86], rs = [6.0, 4.2, 2.8];
    for (var i = 0; i < 3; i++) {
      final c = Offset(sx + (alvo.dx - sx) * ks[i], sy + (alvo.dy - sy) * ks[i]);
      final bolha = tremer(Path()..addOval(Rect.fromCircle(center: c, radius: rs[i])), amp: .35, semente: semente + i, passo: 3);
      canvas.drawPath(bolha, tinta);
      canvas.drawPath(bolha, inkFino);
    }
    canvas.drawPath(corpo, ink..style = PaintingStyle.fill);
    canvas.drawPath(corpo, ink..style = PaintingStyle.stroke);
    canvas.drawPath(corpo, tinta);
    esboco(corpo, semente);
    escreve();
    return;
  }
  final cauda = _caminhoDaCauda(tipo, cx, cy, a, b, alvo, tipo == 'sussurro' ? 1.0 : .94, semente + 5);
  if (tipo == 'sussurro') {
    canvas.drawPath(corpo, tinta);
    canvas.drawPath(tracejar(corpo, traco: 5, vao: 4), inkFino..strokeWidth = sw);
    canvas.drawPath(cauda, tinta);
    // Contorno aberto da cauda: a base se funde com o balão.
    final aberto = Path();
    var primeiro = true;
    for (final m in cauda.computeMetrics()) {
      final tot = m.length;
      aberto.addPath(m.extractPath(0, tot * .985), Offset.zero);
      primeiro = false;
    }
    if (!primeiro) canvas.drawPath(aberto, inkFino);
    escreve();
    return;
  }
  // Balão e cauda viram um caminho só: um contorno, uma tinta, sem linha na base da cauda.
  final todo = Path.combine(PathOperation.union, corpo, cauda);
  canvas.drawPath(todo, ink..style = PaintingStyle.fill);
  canvas.drawPath(todo, ink..style = PaintingStyle.stroke);
  canvas.drawPath(todo, tinta);
  esboco(todo, semente);
  escreve();
}

/// Caixa de narração (amarela, canto reto) no topo do quadro.
void pintarNarracao(Canvas canvas, BalaoDoQuadro b, int semente) {
  final r = RRect.fromRectAndRadius(Rect.fromLTWH(b.nx, b.ny, b.nw, b.nh), const Radius.circular(5));
  desenharRascunho(canvas, Path()..addRRect(r), preencher: const Color(0xFFF1C24A), tinta: tintaDoBalao, largura: 2.6, semente: semente, amp: .6, desvio: Offset.zero);
  for (var i = 0; i < b.linhas.length; i++) {
    _texto(canvas, b.linhas[i], Offset(b.nx + 9, b.ny + 6 + _lh * (i + .5)), _fs, const Color(0xFF1A1A1A), esquerda: true);
  }
}

/// Ponta da cauda de um balão do quadro de altura [h].
Offset pontaDoBalao(BalaoDoQuadro b, double h) {
  final g = b.topoDoAtor;
  final cy = h - b.subida;
  if (g == null) return Offset(b.cx, cy + b.b + 22);
  final topoY = h - b.alturaDoAtor;
  return Offset(g.dx + ((b.cx - g.dx) * -.15).clamp(-10.0, 10.0), topoY - 3);
}

/// Balão do quadro (posição final) desenhado sozinho para animar a entrada.
class PintorDeBalaoDoQuadro extends CustomPainter {
  PintorDeBalaoDoQuadro(this.b, this.altura, this.semente);
  final BalaoDoQuadro b;
  final double altura;
  final int semente;

  @override
  void paint(Canvas canvas, Size size) {
    if (b.narracao) {
      pintarNarracao(canvas, b, semente);
      return;
    }
    pintarBalao(
      canvas,
      tipo: b.tipo,
      cx: b.cx,
      cy: altura - b.subida,
      a: b.a,
      b: b.b,
      linhas: b.linhas,
      tintura: tintaDoPersonagem(b.quem),
      ponta: pontaDoBalao(b, altura),
      semente: semente,
    );
  }

  @override
  bool shouldRepaint(PintorDeBalaoDoQuadro o) => o.b != b || o.altura != altura || o.semente != semente;
}

/// Mede um balão avulso (fora de um quadro): semieixos e linhas.
({double a, double b, double bk, List<String> linhas}) medirBalao(String texto, double maxW, {String tipo = 'fala'}) {
  final e = estiloDoBalao(tamanho: tipo == 'grito' ? _fs + 3 : _fs);
  final f = _ajustarOval(textoDoBalao(texto), maxW, e);
  var a = f.a, b = f.b;
  if (tipo == 'sussurro') {
    a += 8;
    b += 5;
  }
  if (tipo == 'grito') {
    a += 6;
    b += 5;
  }
  return (a: a, b: b, bk: b * (tipo == 'grito' ? 1.25 : tipo == 'pensamento' ? 1.1 : 1.03), linhas: [for (final l in f.linhas) l.t]);
}
