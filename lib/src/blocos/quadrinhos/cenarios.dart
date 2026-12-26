import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../comum/rascunho.dart';
import 'balao_layout.dart' show larguraDoQuadro;

/// Cenários que o pacote desenha. Outro nome vira `neutro`.
///
/// Paleta em lilás e ameixa, longe do vermelho/jeans da Fernanda, da mostarda
/// do Matheus e do verde do Moore, para os personagens se destacarem.
const cenariosDeHQ = ['sala', 'parede', 'tom', 'foco', 'noite', 'porta', 'mesa', 'quarto', 'almofada', 'cozinha', 'rua', 'escola', 'laboratorio', 'neutro'];

/// Fundo de um quadro de 240 unidades de largura e [altura] de altura, em
/// traço de lápis (bordas tremidas, preenchimento um pouco fora da linha).
class CenarioHQ extends StatelessWidget {
  const CenarioHQ({super.key, required this.nome, required this.escuro, this.altura = 206, this.variante = 0, this.semente = 1});
  final String nome;
  final bool escuro;
  final double altura;
  final int variante, semente;

  @override
  Widget build(BuildContext context) => RepaintBoundary(
        child: CustomPaint(
          size: Size(larguraDoQuadro, altura),
          painter: _PintorDoCenario(cenariosDeHQ.contains(nome) ? nome : 'neutro', escuro, variante, semente),
        ),
      );
}

const _roxo = Color(0xFF5E3F96), _roxoEscuro = Color(0xFF4A2F7A), _lilas = Color(0xFFEDE5FB), _madeira = Color(0xFFB9773F), _ouro = Color(0xFFF1C24A);

class _PintorDoCenario extends CustomPainter {
  _PintorDoCenario(this.nome, this.escuro, this.v, this.semente);
  final String nome;
  final bool escuro;
  final int v, semente;

  late Canvas c;
  late double h;
  int _n = 0;
  static const _w = larguraDoQuadro;

  Color m(Color x) => escuro ? Color.lerp(x, const Color(0xFF14131B), .62)! : x;
  Color _borda(Color x) => Color.lerp(m(x), const Color(0xFF000000), .38)!;

  void forma(Path p, Color fill, {bool contorno = true, double larg = 1.3, double amp = .7}) {
    _n++;
    desenharRascunho(c, p, preencher: m(fill), tinta: contorno ? _borda(fill).withValues(alpha: .8) : null, largura: larg, semente: semente + _n * 3, amp: amp, duplo: contorno);
  }

  void ret(Rect r, Color fill, {double raio = 0, bool contorno = true, double larg = 1.3, double amp = .7}) =>
      forma(Path()..addRRect(RRect.fromRectAndRadius(r, Radius.circular(raio))), fill, contorno: contorno, larg: larg, amp: amp);

  void oval(Rect r, Color fill, {bool contorno = true, double larg = 1.3}) => forma(Path()..addOval(r), fill, contorno: contorno, larg: larg, amp: .5);

  void linha(Offset a, Offset b, Color cor, double larg, {double alfa = 1, double amp = .6}) {
    _n++;
    final p = tremerPontos([a, b], fechado: false, amp: amp, semente: semente + _n, passo: 7);
    c.drawPath(p, Paint()..color = m(cor).withValues(alpha: alfa)..style = PaintingStyle.stroke..strokeWidth = larg..strokeCap = StrokeCap.round);
  }

  void tracoLivre(Path p, Color cor, double larg, {double alfa = 1}) {
    _n++;
    c.drawPath(tremer(p, amp: .5, semente: semente + _n, passo: 5), Paint()..color = m(cor).withValues(alpha: alfa)..style = PaintingStyle.stroke..strokeWidth = larg..strokeCap = StrokeCap.round);
  }

  // ---------- padrões
  void papelDeParede(double alturaTotal, [Color base = _lilas, Color desenho = const Color(0xFFDCD0F5)]) {
    c.drawRect(Rect.fromLTWH(0, 0, _w, alturaTotal), Paint()..color = m(base));
    final rnd = math.Random(semente + 5);
    final p = Paint()..color = m(desenho);
    for (var x = 0; x < _w / 20 + 1; x++) {
      for (var y = 0; y < alturaTotal / 20 + 1; y++) {
        final j = Offset(rnd.nextDouble() - .5, rnd.nextDouble() - .5) * .9;
        final o = Offset(x * 20.0 + 10, y * 20.0 + 10) + j;
        c.drawPath(Path()..moveTo(o.dx, o.dy - 5)..lineTo(o.dx + 3, o.dy)..lineTo(o.dx, o.dy + 5)..lineTo(o.dx - 3, o.dy)..close(), p);
        c.drawCircle(Offset(x * 20.0, y * 20.0) + j, 1.4, p);
      }
    }
  }

  void veludo(Rect r, {double alfa = .13}) {
    final p = Paint()..color = m(const Color(0xFF000000)).withValues(alpha: alfa)..strokeWidth = 2;
    c.save();
    c.clipRect(r);
    for (var x = r.left; x < r.right; x += 5) {
      c.drawLine(Offset(x + 1, r.top), Offset(x + 1, r.bottom), p);
    }
    c.restore();
  }

  void piso(double y) {
    final r = Rect.fromLTWH(-4, y, _w + 8, h - y + 4);
    c.drawRect(r, Paint()..color = m(_madeira));
    c.save();
    c.clipRect(r);
    final tinta = Paint()..color = m(const Color(0xFF000000)).withValues(alpha: .2)..strokeWidth = 1.2;
    for (var j = 0; y + j * 18 < h; j++) {
      final yy = y + j * 18 + 17.5;
      c.drawLine(Offset(0, yy), Offset(_w, yy), tinta);
      final off = (j % 2) * 40.0;
      for (var x = 58 - off; x < _w; x += 90) {
        c.drawLine(Offset(x, yy - 17.5), Offset(x, yy), tinta..color = m(const Color(0xFF000000)).withValues(alpha: .16));
      }
      for (var x = 6 - off; x < _w; x += 90) {
        c.drawPath(Path()..moveTo(x, yy - 10)..quadraticBezierTo(x + 7, yy - 13, x + 30, yy - 10), Paint()..color = m(const Color(0xFF000000)).withValues(alpha: .1)..style = PaintingStyle.stroke..strokeWidth = 1);
      }
    }
    c.restore();
    c.drawRect(Rect.fromLTWH(-4, y - 2, _w + 8, 5), Paint()..color = m(const Color(0xFFFFFFF8)));
    linha(Offset(0, y + 3), Offset(_w, y + 3), const Color(0xFF000000), 1.2, alfa: .35);
  }

  // ---------- objetos
  void janela(double x, double y, {double lw = 70, double lh = 62, bool dia = false}) {
    ret(Rect.fromLTWH(x - 4, y - 4, lw + 8, lh + 8), const Color(0xFFFFFFF8), raio: 5);
    final ceu = dia ? const Color(0xFFBDE4F7) : const Color(0xFF2B2E6B);
    c.drawRect(Rect.fromLTWH(x, y, lw, lh), Paint()..color = m(ceu));
    c.save();
    c.clipRect(Rect.fromLTWH(x, y, lw, lh));
    if (!dia) {
      c.drawCircle(Offset(x + lw * .7, y + lh * .32), lh * .15, Paint()..color = m(const Color(0xFFFFF3C4)));
      c.drawCircle(Offset(x + lw * .76, y + lh * .27), lh * .13, Paint()..color = m(ceu));
      for (final s in const [[.2, .25], [.4, .6], [.15, .75], [.55, .2], [.85, .75]]) {
        c.drawCircle(Offset(x + lw * s[0], y + lh * s[1]), 1.3, Paint()..color = m(const Color(0xFFFFFFFF)));
      }
    } else {
      c.drawCircle(Offset(x + lw * .72, y + lh * .3), lh * .13, Paint()..color = m(const Color(0xFFFFE08A)));
    }
    c.drawRect(Rect.fromLTWH(x, y + lh * .68, lw, lh * .32), Paint()..color = m(dia ? const Color(0xFF9CC7A8) : const Color(0xFF3B3F86)));
    for (final a in const [.08, .3, .52, .74]) {
      c.drawRect(Rect.fromLTWH(x + lw * a, y + lh * .55, lw * .16, lh * .45), Paint()..color = m(dia ? const Color(0xFF7FAE92) : const Color(0xFF1F2257)));
      c.drawRect(Rect.fromLTWH(x + lw * a + 3, y + lh * .62, 3, 3), Paint()..color = m(_ouro));
    }
    c.restore();
    linha(Offset(x + lw / 2, y), Offset(x + lw / 2, y + lh), const Color(0xFFFFFFF8), 3);
    linha(Offset(x, y + lh / 2), Offset(x + lw, y + lh / 2), const Color(0xFFFFFFF8), 3);
  }

  void moldura(double x, double y, double mw, double mh, {String? tema}) {
    ret(Rect.fromLTWH(x, y, mw, mh), const Color(0xFFC98A3D));
    c.drawRect(Rect.fromLTWH(x + 4, y + 4, mw - 8, mh - 8), Paint()..color = m(const Color(0xFFFFF7E2)));
    final cx = x + mw / 2, cy = y + mh / 2;
    if (tema == 'pizza') {
      c.drawCircle(Offset(cx, cy), 11, Paint()..color = m(const Color(0xFFF2B632)));
      c.drawCircle(Offset(cx, cy), 11, Paint()..color = m(const Color(0xFFD39A4C))..style = PaintingStyle.stroke..strokeWidth = 3);
      c.drawCircle(Offset(cx - 4, cy - 3), 2.4, Paint()..color = m(const Color(0xFFC2412B)));
      c.drawCircle(Offset(cx + 4, cy + 3), 2.4, Paint()..color = m(const Color(0xFFC2412B)));
    } else if (tema == 'paisagem') {
      c.drawPath(Path()..moveTo(x + 8, y + mh - 8)..lineTo(x + 16, y + mh - 18)..lineTo(x + 22, y + mh - 12)..lineTo(x + 27, y + mh - 19)..lineTo(x + 34, y + mh - 8)..close(), Paint()..color = m(const Color(0xFF6D9FFF)));
      c.drawCircle(Offset(x + mw - 12, y + 12), 3, Paint()..color = m(_ouro));
    }
  }

  void lampada(double x, double y) {
    c.drawPath(Path()..moveTo(x - 30, y + 2)..lineTo(x - 16, y)..lineTo(x + 16, y)..lineTo(x + 30, y + 2)..lineTo(x + 40, y + 70)..lineTo(x - 40, y + 70)..close(), Paint()..color = m(const Color(0xFFFFF3C4)).withValues(alpha: .35));
    linha(Offset(x, y), Offset(x, y + 90), _roxoEscuro, 3);
    forma(Path()..moveTo(x - 16, y)..lineTo(x - 10, y - 22)..lineTo(x + 10, y - 22)..lineTo(x + 16, y)..close(), _ouro);
  }

  void encosto(double y) {
    final p = Path()
      ..moveTo(-10, y + 8)
      ..quadraticBezierTo(-10, y, 4, y)
      ..lineTo(_w - 4, y)
      ..quadraticBezierTo(_w + 10, y, _w + 10, y + 8)
      ..lineTo(_w + 10, h + 4)
      ..lineTo(-10, h + 4)
      ..close();
    forma(p, _roxo, larg: 1.6);
    veludo(Rect.fromLTWH(0, y, _w, h - y));
    linha(Offset(_w / 2, y + 6), Offset(_w / 2, h), _roxoEscuro, 2);
    linha(Offset(4, y + 5), Offset(_w - 4, y + 5), const Color(0xFF7A58B5), 3, alfa: .8);
    c.drawCircle(Offset(_w * .25, y + 30), 2.2, Paint()..color = m(const Color(0xFF3E2768)));
    c.drawCircle(Offset(_w * .75, y + 30), 2.2, Paint()..color = m(const Color(0xFF3E2768)));
  }

  void meiaTinta(Color cor, double op) {
    // Retícula de pontos a 45 graus que some de cima para baixo.
    final p = Paint()..color = m(cor);
    final d = math.sqrt(_w * _w + h * h);
    const passo = 7.0;
    final cs = math.cos(math.pi / 4), sn = math.sin(math.pi / 4);
    for (var gx = -d; gx < d; gx += passo) {
      for (var gy = -d; gy < d; gy += passo) {
        final x = gx * cs - gy * sn + _w / 2, y = gx * sn + gy * cs + h / 2;
        if (x < 0 || x > _w || y < 0 || y > h) continue;
        final f = (1 - y / (h * .75)).clamp(0.0, 1.0);
        if (f <= 0) continue;
        c.drawCircle(Offset(x, y), 1.6, p..color = m(cor).withValues(alpha: op * f));
      }
    }
  }

  void raios(Color cor, double cy) {
    final p = Paint()..color = m(cor);
    final cx = _w / 2;
    final base = math.min(math.max(_w, h), 300.0);
    final r2 = math.max(_w, h) * 1.2;
    const n = 46;
    for (var i = 0; i < n; i++) {
      final a = i / n * 2 * math.pi + (i % 3) * .03;
      final r1 = base * (.42 + ((i * 37) % 11) / 60);
      final w = 1.2 + (i % 4) * .9;
      c.drawPath(
        Path()
          ..moveTo(cx + r1 * math.cos(a), cy + r1 * math.sin(a))
          ..lineTo(cx + r2 * math.cos(a - .02 * w), cy + r2 * math.sin(a - .02 * w))
          ..lineTo(cx + r2 * math.cos(a + .02 * w), cy + r2 * math.sin(a + .02 * w))
          ..close(),
        p,
      );
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    c = canvas;
    h = size.height;
    _n = 0;
    c.save();
    c.clipRect(Offset.zero & size);
    switch (nome) {
      case 'sala':
        papelDeParede(h);
        switch (v % 4) {
          case 0:
            janela(18, 22);
          case 1:
            moldura(150, 26, 50, 38, tema: 'pizza');
            lampada(200, 24);
          case 2:
            janela(150, 22);
            moldura(22, 30, 38, 30, tema: 'paisagem');
          default:
            lampada(36, 24);
            moldura(100, 28, 50, 36, tema: 'paisagem');
        }
        encosto(h - 108);
      case 'parede':
        papelDeParede(h);
        switch (v % 3) {
          case 0:
            janela(150, 22);
          case 1:
            moldura(24, 28, 40, 32, tema: 'paisagem');
        }
      case 'tom':
        final cor = const [Color(0xFFFFF3C4), Color(0xFFEDE5FB), Color(0xFFFFE1E1)][v % 3];
        c.drawRect(Offset.zero & size, Paint()..color = m(cor));
        meiaTinta(const [Color(0xFFF1C24A), Color(0xFF8A53FF), Color(0xFFF04242)][v % 3], .55);
      case 'foco':
        c.drawRect(Offset.zero & size, Paint()..color = m(const [Color(0xFFFFF3C4), Color(0xFFEDE5FB)][v % 2]));
        raios(const [Color(0xFFE9B530), Color(0xFFB9A3EE)][v % 2], math.max(h * .5, h - 120));
      case 'noite':
        c.drawRect(Offset.zero & size, Paint()..color = m(const Color(0xFF2B2E6B)));
        final rnd = math.Random(semente + 9);
        for (var i = 0; i < 20; i++) {
          c.drawCircle(Offset(rnd.nextDouble() * _w, rnd.nextDouble() * h * .7), .8 + rnd.nextDouble() * 1.4, Paint()..color = m(const Color(0xFFFFF2B8)));
        }
        c.drawCircle(Offset(_w * .8, h * .2), 14, Paint()..color = m(const Color(0xFFFFF3C4)));
        c.drawCircle(Offset(_w * .85, h * .17), 12, Paint()..color = m(const Color(0xFF2B2E6B)));
        meiaTinta(const Color(0xFF000000), .3);
      case 'porta':
        c.drawRect(Offset.zero & size, Paint()..color = m(_roxo));
        veludo(Offset.zero & size);
        final luz = Rect.fromLTWH(50, 18, 140, h);
        c.drawRect(luz, Paint()..color = m(const Color(0xFFFFF7D6)));
        c.drawRect(luz, Paint()..shader = const RadialGradient(center: Alignment(0, -.2), radius: .75, colors: [Color(0xF2FFFFFF), Color(0x1AFFE08A)]).createShader(luz));
        forma(Path()..moveTo(190, 18)..lineTo(232, 4)..lineTo(232, h)..lineTo(190, h)..close(), const Color(0xFF8B5A2B), larg: 1.6);
        linha(const Offset(200, 24), Offset(200, h), const Color(0xFF000000), 1.2, alfa: .2);
        c.drawCircle(Offset(222, h * .6), 4, Paint()..color = m(_ouro));
      case 'mesa':
        c.drawRect(Offset.zero & size, Paint()..color = m(_madeira));
        piso(-4);
      case 'quarto':
        papelDeParede(h, const Color(0xFFE6EEFF), const Color(0xFFD3DEF7));
        piso(h - 70);
        janela(150, 20, dia: true);
        ret(Rect.fromLTWH(14, h - 108, 80, 38), const Color(0xFFF2A6B8), raio: 8);
        ret(Rect.fromLTWH(10, h - 120, 18, 50), const Color(0xFFE88BA2), raio: 6);
      case 'almofada':
        papelDeParede(h);
        janela(160, 18);
        piso(h - 70);
        oval(Rect.fromLTWH(10, h - 40, 220, 30), _ouro);
        tracoLivre(Path()..addOval(Rect.fromLTWH(22, h - 35, 196, 20)), const Color(0xFFD9A21E), 1.6, alfa: .8);
      case 'cozinha':
        c.drawRect(Offset.zero & size, Paint()..color = m(const Color(0xFFE6F4EA)));
        for (var x = 0.0; x < _w; x += 24) {
          linha(Offset(x, 0), Offset(x, h), const Color(0xFFB9D9C4), 1, alfa: .8);
        }
        for (var y = 0.0; y < h; y += 24) {
          linha(Offset(0, y), Offset(_w, y), const Color(0xFFB9D9C4), 1, alfa: .8);
        }
        ret(Rect.fromLTWH(14, 18, 80, 34), const Color(0xFFC9E3D2), raio: 4);
        ret(Rect.fromLTWH(-4, h - 78, _w + 8, 90), const Color(0xFFD9D2C3), raio: 0);
        ret(Rect.fromLTWH(-4, h - 84, _w + 8, 10), const Color(0xFFF4F1EA));
        oval(Rect.fromLTWH(150, h - 110, 56, 26), const Color(0xFFB8B3A8));
      case 'rua':
        c.drawRect(Offset.zero & size, Paint()..color = m(const Color(0xFFCDEBFA)));
        const cores = [Color(0xFFF2C9A0), Color(0xFFD9B8F0), Color(0xFFF0E0A0), Color(0xFFA9D9C0)];
        final chao = h - 56;
        for (var i = 0; i < 4; i++) {
          final bx = -6 + i * 64.0, bh = h * (.3 + .1 * ((i * 5) % 3));
          ret(Rect.fromLTWH(bx, chao - bh, 58, bh), cores[i]);
          for (var j = 0; j < 3; j++) {
            for (var k = 0; k < math.max(1, (bh / 30).floor()); k++) {
              c.drawRect(Rect.fromLTWH(bx + 8 + j * 16, chao - bh + 10 + k * 26, 9, 12), Paint()..color = m(const Color(0xFFFFF8E0)));
            }
          }
        }
        ret(Rect.fromLTWH(-4, chao, _w + 8, 60), const Color(0xFF9AA0AA));
        for (var x = 6.0; x < _w; x += 36) {
          linha(Offset(x, chao + 30), Offset(x + 20, chao + 30), const Color(0xFFFFFFFF), 3);
        }
      case 'escola':
        papelDeParede(h, const Color(0xFFEFF3D8), const Color(0xFFE2E8C2));
        piso(h - 52);
        ret(Rect.fromLTWH(20, 18, 200, h - 90), const Color(0xFF2F5D50), raio: 4, larg: 1.8);
        tracoLivre(Path()..moveTo(40, 50)..quadraticBezierTo(70, 36, 100, 52)..moveTo(40, 76)..lineTo(130, 76), const Color(0xFFF2F2E8), 2.2, alfa: .85);
      case 'laboratorio':
        papelDeParede(h, const Color(0xFFE6F1F4), const Color(0xFFD3E4EA));
        piso(h - 52);
        ret(Rect.fromLTWH(10, h - 130, _w - 20, 10), const Color(0xFF8B7355));
        for (var i = 0; i < 3; i++) {
          ret(Rect.fromLTWH(24 + i * 34.0, h - 170, 16, 40), const [Color(0xFF9FE0B5), Color(0xFFF2A6B8), Color(0xFFA6C8F2)][i], raio: 6);
        }
      default:
        c.drawRect(Offset.zero & size, Paint()..color = m(const Color(0xFFF4F1EA)));
        piso(h - 50);
    }
    c.restore();
  }

  @override
  bool shouldRepaint(_PintorDoCenario o) => o.nome != nome || o.escuro != escuro || o.v != v || o.semente != semente;
}
