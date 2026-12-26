import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../blocos/midia/imagem.dart' show ImagemReservada;
import '../tema/tema_blocos.dart';
import 'arquivos.dart';

/// Nomes das ilustrações do catálogo que o pacote desenha.
const ilustracoesDoCatalogo = ['pizza', 'slices', 'tri', 'sky', 'plane', 'apple', 'shape', 'phoneShot', 'tree'];

Color _h(int v) => Color(0xFF000000 | v);

/// Ilustração do catálogo (`svg: "tri"` ou `svg: ["slices", 8]`). Null se o
/// nome não existe aqui.
Widget? ilustracaoDoCatalogo(Object? spec, {BuildContext? contexto}) {
  String? nome;
  List<Object?> args = const [];
  if (spec is List && spec.isNotEmpty) {
    nome = '${spec.first}';
    args = spec.sublist(1);
  } else if (spec is String) {
    nome = spec;
  }
  if (nome == null || !ilustracoesDoCatalogo.contains(nome)) return null;
  num n(int i, num padrao) => i < args.length && args[i] is num ? args[i] as num : padrao;
  switch (nome) {
    case 'pizza':
      final sz = n(1, 200).toDouble();
      return _Ilustracao(Size(sz, sz), 'pizza', (c, s, t) => _pizza(c, n(0, 8).toInt(), sz));
    case 'slices':
      final k = n(0, 8).toInt().clamp(2, 64);
      final hw = 70 * math.sin(math.pi / k);
      final w = math.max(300.0, k * hw + 2 * hw + 20);
      return _Ilustracao(Size(w, 140), '$k fatias lado a lado', (c, s, t) => _slices(c, k, w, t));
    case 'tri':
      return _Ilustracao(const Size(300, 200), 'triângulo retângulo', (c, s, t) => _tri(c, args.isNotEmpty && args.first == false));
    case 'sky':
      final noite = args.isNotEmpty && (args.first == true || (args.first is num && args.first != 0));
      return _Ilustracao(const Size(400, 240), noite ? 'rua à noite' : 'rua de dia', (c, s, t) => _ceu(c, noite));
    case 'plane':
      return _Ilustracao(const Size(400, 400), 'trajetória de uma bola', (c, s, t) => _plano(c, t));
    case 'apple':
      return _Ilustracao(const Size(160, 160), 'maçã', (c, s, t) => _maca(c));
    case 'shape':
      final k = args.isNotEmpty ? '${args.first}' : 'circ';
      return _Ilustracao(const Size(120, 120), k, (c, s, t) => _forma(c, k));
    case 'phoneShot':
      return _Ilustracao(const Size(400, 400), 'foto de pizza', (c, s, t) => _foto(c));
    case 'tree':
      return _Ilustracao(const Size(320, 220), 'gravura de uma macieira com um homem sentado', (c, s, t) => _gravura(c));
  }
  return null;
}

/// Imagem de um bloco: ilustração do catálogo, arquivo do app ou reserva.
Widget imagemOuIlustracao(BuildContext context, Object? spec, {String? alt, BoxFit fit = BoxFit.contain, double proporcao = 4 / 3}) {
  final ilu = ilustracaoDoCatalogo(spec);
  if (ilu != null) return ilu;
  final id = spec is String ? spec : (spec is List && spec.isNotEmpty ? '${spec.first}' : null);
  final img = imagemDe(context, id);
  if (img != null) {
    return Image(image: img, fit: fit, semanticLabel: alt, errorBuilder: (_, e, s) => ImagemReservada(nome: id ?? 'imagem', proporcao: proporcao));
  }
  return ImagemReservada(nome: id ?? 'imagem', proporcao: proporcao);
}

typedef _Desenho = void Function(Canvas c, Size vb, Color texto);

class _Ilustracao extends StatelessWidget {
  const _Ilustracao(this.vb, this.rotulo, this.desenho);
  final Size vb;
  final String rotulo;
  final _Desenho desenho;

  @override
  Widget build(BuildContext context) {
    final t = TemaBlocos.coresDe(context).tinta;
    return Semantics(
      image: true,
      label: rotulo,
      child: AspectRatio(
        aspectRatio: vb.width / vb.height,
        child: CustomPaint(painter: _Vetor(vb, desenho, t)),
      ),
    );
  }
}

class _Vetor extends CustomPainter {
  _Vetor(this.vb, this.desenho, this.texto);
  final Size vb;
  final _Desenho desenho;
  final Color texto;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width / vb.width, size.height / vb.height);
    canvas.save();
    canvas.translate((size.width - vb.width * s) / 2, (size.height - vb.height * s) / 2);
    canvas.scale(s);
    canvas.clipRect(Offset.zero & vb);
    desenho(canvas, vb, texto);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Vetor o) => o.vb != vb || o.texto != texto;
}

Paint _p(Color c) => Paint()..color = c;
Paint _l(Color c, double w, {bool redondo = false}) => Paint()
  ..color = c
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..strokeJoin = StrokeJoin.round
  ..strokeCap = redondo ? StrokeCap.round : StrokeCap.butt;

void _texto(Canvas c, String s, Offset centro, double tam, Color cor) {
  final tp = TextPainter(text: TextSpan(text: s, style: TextStyle(fontSize: tam, color: cor)), textDirection: TextDirection.ltr)..layout();
  tp.paint(c, centro - Offset(tp.width / 2, tp.height / 2));
}

void _pizza(Canvas c, int n, double sz) {
  final r = sz / 2 - 8, m = sz / 2;
  c.drawCircle(Offset(m, m), r + 6, _p(_h(0xC98A3D)));
  c.drawCircle(Offset(m, m), r, _p(_h(0xF1C24A)));
  for (final (x, y) in const [(.3, .2), (-.35, .25), (.1, -.45), (-.2, -.3), (.45, -.15), (-.05, .5), (.25, .55), (-.5, -.05)]) {
    c.drawCircle(Offset(m + x * r, m + y * r), r * .1, _p(_h(0xC0392B)));
  }
  for (var i = 0; i < n; i++) {
    final a = i * 2 * math.pi / n;
    c.drawLine(Offset(m, m), Offset(m + math.cos(a) * (r + 6), m + math.sin(a) * (r + 6)), _l(_h(0x8A5A1F), 2));
  }
}

void _slices(Canvas c, int n, double w, Color texto) {
  const r = 70.0, y0 = 30.0;
  final a = 2 * math.pi / n, hw = r * math.sin(a / 2);
  for (var i = 0; i < n; i++) {
    final x = 20 + hw + i * hw;
    final up = i.isEven;
    final cor = i < n / 2 ? _h(0xF1C24A) : _h(0xF6CF63);
    final dy = r * math.cos(a / 2);
    final path = Path();
    if (up) {
      path
        ..moveTo(x, y0)
        ..lineTo(x - hw, y0 + dy)
        ..quadraticBezierTo(x, y0 + r + 6, x + hw, y0 + dy)
        ..close();
    } else {
      path
        ..moveTo(x, y0 + r)
        ..lineTo(x - hw, y0 + r - dy)
        ..quadraticBezierTo(x, y0 - 6, x + hw, y0 + r - dy)
        ..close();
    }
    c.drawPath(path, _p(cor));
    c.drawPath(path, _l(_h(0xC98A3D), 3));
  }
  _texto(c, '$n fatias', Offset(w / 2, 132), 13, texto);
}

void _tri(Canvas c, bool comHipotenusa) {
  c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 300, 200), const Radius.circular(16)), _p(_h(0xF4EFFF)));
  final t = Path()
    ..moveTo(50, 160)
    ..lineTo(250, 160)
    ..lineTo(50, 40)
    ..close();
  c.drawPath(t, _p(_h(0xDDFBE8)));
  c.drawPath(t, _l(_h(0x222222), 4));
  c.drawPath(Path()..moveTo(50, 140)..relativeLineTo(20, 0)..relativeLineTo(0, 20), _l(_h(0x222222), 3));
  if (comHipotenusa) {
    c.drawLine(const Offset(50, 40), const Offset(250, 160), _l(_h(0x8A53FF), 7));
  }
}

void _ceu(Canvas c, bool noite) {
  c.drawRect(const Rect.fromLTWH(0, 0, 400, 240), _p(noite ? _h(0x1B1F4A) : _h(0x8FD3FF)));
  if (noite) {
    c.drawCircle(const Offset(320, 56), 26, _p(_h(0xF4F1D0)));
    c.drawCircle(const Offset(332, 48), 24, _p(_h(0x1B1F4A)));
    for (final (x, y) in const [(40.0, 30.0), (90.0, 60.0), (150.0, 24.0), (220.0, 50.0), (270.0, 90.0), (60.0, 90.0)]) {
      c.drawCircle(Offset(x, y), 2, _p(_h(0xFFFFFF)));
    }
  } else {
    c.drawCircle(const Offset(320, 56), 30, _p(_h(0xFFE066)));
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      c.drawLine(Offset(320 + math.cos(a) * 38, 56 + math.sin(a) * 38), Offset(320 + math.cos(a) * 50, 56 + math.sin(a) * 50), _l(_h(0xFFE066), 4));
    }
  }
  final claro = noite ? _h(0x3A2F5B) : _h(0xB89CFF), escuro = noite ? _h(0x2E2848) : _h(0x8A53FF);
  c.drawRect(const Rect.fromLTWH(30, 110, 90, 110), _p(claro));
  c.drawRect(const Rect.fromLTWH(140, 80, 110, 140), _p(escuro));
  c.drawRect(const Rect.fromLTWH(270, 130, 100, 90), _p(claro));
  const janelas = [(45.0, 125.0), (80.0, 125.0), (45.0, 165.0), (80.0, 165.0), (160.0, 100.0), (200.0, 100.0), (160.0, 140.0), (200.0, 140.0), (160.0, 180.0), (200.0, 180.0), (290.0, 150.0), (330.0, 150.0)];
  for (var i = 0; i < janelas.length; i++) {
    final cor = noite ? (i % 3 != 0 ? _h(0xFFE38A) : _h(0x2B2440)) : _h(0xE8F4FF);
    c.drawRect(Rect.fromLTWH(janelas[i].$1, janelas[i].$2, 22, 24), _p(cor));
  }
  c.drawRect(const Rect.fromLTWH(0, 220, 400, 20), _p(noite ? _h(0x22202E) : _h(0x6B6577)));
}

void _plano(Canvas c, Color texto) {
  c.drawRect(const Rect.fromLTWH(0, 0, 400, 400), _p(_h(0xF4EFFF)));
  for (var i = 0; i < 9; i++) {
    c.drawLine(Offset(40.0 + i * 40, 40), Offset(40.0 + i * 40, 360), _l(_h(0xDCD0F5), 1));
    c.drawLine(Offset(40, 40.0 + i * 40), Offset(360, 40.0 + i * 40), _l(_h(0xDCD0F5), 1));
  }
  final curva = Path()
    ..moveTo(60, 340)
    ..quadraticBezierTo(200, -40, 340, 340);
  for (final m in curva.computeMetrics()) {
    for (var d = 0.0; d < m.length; d += 14) {
      final p = m.getTangentForOffset(d)!.position;
      c.drawCircle(p, 3, _p(_h(0x8A53FF)));
    }
  }
  c.drawCircle(const Offset(60, 340), 12, _p(_h(0xF04242)));
  _texto(c, 'trajetória de uma bola', const Offset(200, 385), 18, _h(0x6B35E0));
}

void _maca(Canvas c) {
  final corpo = Path()
    ..moveTo(80, 44)
    ..cubicTo(50, 26, 18, 48, 24, 88)
    ..cubicTo(29, 122, 54, 146, 80, 140)
    ..cubicTo(106, 146, 131, 122, 136, 88)
    ..cubicTo(142, 48, 110, 26, 80, 44)
    ..close();
  c.drawPath(corpo, _p(_h(0xF04242)));
  c.drawPath(Path()..moveTo(40, 70)..cubicTo(42, 56, 54, 48, 64, 48), _l(const Color(0x80FFFFFF), 7, redondo: true));
  c.drawPath(Path()..moveTo(80, 46)..cubicTo(80, 32, 84, 22, 90, 16), _l(_h(0x5A3A1A), 6, redondo: true));
  c.drawPath(Path()..moveTo(88, 30)..cubicTo(102, 18, 120, 22, 124, 30)..cubicTo(112, 40, 96, 40, 88, 30)..close(), _p(_h(0x37C46D)));
}

/// Gravura em traço de uma macieira com um homem sentado (jornal de 1666).
void _gravura(Canvas c) {
  const papel = Color(0xFFF3EEDF), tinta = Color(0xFF1D1A14);
  c.drawRect(const Rect.fromLTWH(0, 0, 320, 220), _p(papel));
  final fino = _l(tinta, 1.4);
  c.drawPath(Path()..moveTo(150, 210)..cubicTo(155, 160, 148, 130, 160, 100)..moveTo(170, 210)..cubicTo(168, 160, 178, 130, 166, 100), fino);
  c.drawPath(
    Path()
      ..moveTo(90, 100)
      ..cubicTo(60, 40, 140, 10, 170, 30)
      ..cubicTo(200, 0, 280, 30, 250, 90)
      ..cubicTo(280, 120, 220, 150, 190, 120)
      ..cubicTo(160, 150, 100, 140, 90, 100)
      ..close(),
    fino,
  );
  final folhas = Path();
  for (var i = 0; i < 22; i++) {
    final x = 100.0 + i * 7, y = 60.0 + (i % 5) * 12;
    folhas..moveTo(x, y)..relativeLineTo(6, -4);
  }
  c.drawPath(folhas, fino);
  final chao = Path()..moveTo(10, 210)..lineTo(310, 210);
  for (var i = 0; i < 30; i++) {
    chao..moveTo(10.0 + i * 10, 214)..relativeLineTo(6, 4);
  }
  c.drawPath(chao, fino);
  c.drawCircle(const Offset(120, 168), 8, fino);
  c.drawPath(
    Path()
      ..moveTo(120, 176)..relativeLineTo(0, 22)
      ..moveTo(110, 186)..relativeLineTo(22, 0)
      ..moveTo(120, 198)..relativeLineTo(-10, 12)
      ..moveTo(120, 198)..relativeLineTo(14, 8),
    fino,
  );
  c.drawCircle(const Offset(128, 140), 6, _p(_h(0xC0392B)));
  c.drawPath(Path()..moveTo(128, 132)..relativeLineTo(0, -6), _l(tinta, 1));
}

void _forma(Canvas c, String k) {
  switch (k) {
    case 'quad':
      c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(20, 20, 80, 80), const Radius.circular(4)), _p(_h(0xF1C24A)));
    case 'tri':
      c.drawPath(Path()..moveTo(60, 16)..lineTo(104, 100)..lineTo(16, 100)..close(), _p(_h(0x37F583)));
    case 'hex':
      c.drawPath(Path()..moveTo(60, 14)..lineTo(100, 37)..lineTo(100, 83)..lineTo(60, 106)..lineTo(20, 83)..lineTo(20, 37)..close(), _p(_h(0x6D9FFF)));
    default:
      c.drawCircle(const Offset(60, 60), 42, _p(_h(0x8A53FF)));
  }
}

void _foto(Canvas c) {
  c.drawRect(const Rect.fromLTWH(0, 0, 400, 400), _p(_h(0xFFE4DC)));
  c.drawCircle(const Offset(200, 210), 140, _p(_h(0xC98A3D)));
  c.drawCircle(const Offset(200, 210), 126, _p(_h(0xF1C24A)));
  for (final (x, y) in const [(160.0, 170.0), (240.0, 180.0), (200.0, 250.0), (150.0, 240.0), (250.0, 250.0), (200.0, 140.0)]) {
    c.drawCircle(Offset(x, y), 13, _p(_h(0xC0392B)));
  }
  c.drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(20, 20, 150, 44), const Radius.circular(22)), _p(_h(0xFFFFFF)));
  _texto(c, '45 cm!!', const Offset(95, 42), 20, _h(0x222222));
}
