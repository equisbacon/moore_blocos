import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../comum/moldura.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/cores_blocos.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class DefSeta extends DefinicaoDeBloco {
  const DefSeta();
  @override
  String get tipo => 'seta';
  @override
  String get nome => 'Seta';
  @override
  String get grupo => 'Layout';
  @override
  String get descricao => 'Liga blocos. "entre" é uma seta solta entre o bloco de cima e o de baixo. "mapa" desenha nós e liga quem você quiser.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('modo', TipoDeCampo.opcao, padrao: 'entre', opcoes: ['entre', 'mapa']),
        ParametroDeBloco('dupla', TipoDeCampo.bool, padrao: false, nota: 'modo entre'),
        ParametroDeBloco('curva', TipoDeCampo.bool, padrao: false, nota: 'modo entre'),
        ParametroDeBloco('nos', TipoDeCampo.lista, nota: '{id, texto, col?, lin?, destaque?}[]; grade de 3 colunas (modo mapa)'),
        ParametroDeBloco('ligacoes', TipoDeCampo.lista, nota: '{de, para, dupla?, curva?, tracejada?, rotulo?, cor?}[] (modo mapa)'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) {
    if (lerTexto(b['modo']) == 'mapa') {
      return MapaDeSetas(
        nos: [for (final n in lerLista(b['nos'])) NoDoMapa.deJson(lerMapa(n))],
        ligacoes: [for (final l in lerLista(b['ligacoes'])) LigacaoDoMapa.deJson(lerMapa(l))],
        semente: sementeDe(b.id),
      );
    }
    return SetaEntre(dupla: lerBool(b['dupla']), curva: lerBool(b['curva']));
  }
}

/// Seta solta entre o bloco de cima e o de baixo.
class SetaEntre extends StatelessWidget {
  const SetaEntre({super.key, this.dupla = false, this.curva = false});
  final bool dupla, curva;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    return Semantics(
      label: dupla ? 'seta nos dois sentidos' : 'seta para baixo',
      child: Center(child: SizedBox(width: curva ? 56 : 28, height: 44, child: CustomPaint(painter: _PintorSetaEntre(c.roxo, dupla, curva)))),
    );
  }
}

class _PintorSetaEntre extends CustomPainter {
  _PintorSetaEntre(this.cor, this.dupla, this.curva);
  final Color cor;
  final bool dupla, curva;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final x = s.width / 2;
    final path = Path()..moveTo(x, dupla ? 8 : 2);
    if (curva) {
      path.cubicTo(s.width - 2, s.height * .3, 2, s.height * .7, x, s.height - 8);
    } else {
      path.lineTo(x, s.height - 8);
    }
    canvas.drawPath(path, p);
    final a = curva ? 0.0 : 0.0;
    canvas.drawPath(Path()..moveTo(x - 8 + a, s.height - 16)..lineTo(x, s.height - 6)..lineTo(x + 8 - a, s.height - 16), p);
    if (dupla) canvas.drawPath(Path()..moveTo(x - 8, 16)..lineTo(x, 6)..lineTo(x + 8, 16), p);
  }

  @override
  bool shouldRepaint(_PintorSetaEntre o) => o.cor != cor || o.dupla != dupla || o.curva != curva;
}

class NoDoMapa {
  const NoDoMapa({required this.id, required this.texto, this.col = 1, this.lin = 1, this.destaque = false});
  final String id, texto;
  final int col, lin;
  final bool destaque;

  factory NoDoMapa.deJson(Map<String, Object?> m) => NoDoMapa(
        id: lerTexto(m['id']) ?? '',
        texto: lerTexto(m['texto']) ?? '',
        col: (lerInteiro(m['col']) ?? 1).clamp(1, 3),
        lin: math.max(1, lerInteiro(m['lin']) ?? 1),
        destaque: lerBool(m['destaque']),
      );
}

class LigacaoDoMapa {
  const LigacaoDoMapa({required this.de, required this.para, this.dupla = false, this.curva = false, this.tracejada = false, this.rotulo, this.cor});
  final String de, para;
  final bool dupla, curva, tracejada;
  final String? rotulo, cor;

  factory LigacaoDoMapa.deJson(Map<String, Object?> m) => LigacaoDoMapa(
        de: lerTexto(m['de']) ?? '',
        para: lerTexto(m['para']) ?? '',
        dupla: lerBool(m['dupla']),
        curva: lerBool(m['curva']),
        tracejada: lerBool(m['tracejada']),
        rotulo: lerTexto(m['rotulo']),
        cor: lerTexto(m['cor']),
      );
}

/// Nós numa grade de 3 colunas, ligados por setas.
class MapaDeSetas extends StatelessWidget {
  const MapaDeSetas({super.key, required this.nos, required this.ligacoes, this.semente = 1});
  final List<NoDoMapa> nos;
  final List<LigacaoDoMapa> ligacoes;
  final int semente;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    if (nos.isEmpty) return const SizedBox.shrink();
    final linhas = nos.fold<int>(1, (m, n) => math.max(m, n.lin));
    final alturaNo = corpo * 3.1;
    final alturaLinha = alturaNo + corpo * 2.3;
    return LayoutBuilder(builder: (context, caixa) {
      final w = caixa.maxWidth;
      final cw = w / 3;
      final h = linhas * alturaLinha;
      final largNo = cw - 14;
      Offset centro(NoDoMapa n) => Offset((n.col - .5) * cw, (n.lin - .5) * alturaLinha);
      final porId = {for (final n in nos) n.id: n};
      return SizedBox(
        width: w,
        height: h,
        child: Stack(children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _PintorDoMapa(
                ligacoes: [for (final l in ligacoes) if (porId[l.de] != null && porId[l.para] != null && l.de != l.para) l],
                centros: {for (final n in nos) n.id: centro(n)},
                meio: Size(largNo, alturaNo),
                c: c,
                corpo: corpo,
              ),
            ),
          ),
          for (final n in nos)
            Positioned(
              left: centro(n).dx - largNo / 2,
              top: centro(n).dy - alturaNo / 2,
              width: largNo,
              height: alturaNo,
              child: Moldura(
                fundo: n.destaque ? c.amarelo.withValues(alpha: .35) : c.cartao,
                borda: n.destaque ? c.amarelo : c.tinta,
                larguraBorda: 2,
                raio: 12,
                semente: semente + n.id.length * 3 + n.col + n.lin,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Center(child: TextoRico(n.texto, alinhar: TextAlign.center, maxLinhas: 2, estilo: FonteBloco.titulo.estilo(tamanho: corpo * .8, cor: c.tinta, peso: FontWeight.w700, altura: 1.15))),
              ),
            ),
        ]),
      );
    });
  }
}

class _PintorDoMapa extends CustomPainter {
  _PintorDoMapa({required this.ligacoes, required this.centros, required this.meio, required this.c, required this.corpo});
  final List<LigacaoDoMapa> ligacoes;
  final Map<String, Offset> centros;
  final Size meio;
  final CoresBlocos c;
  final double corpo;

  /// Ponto onde a reta de [a] para [b] sai do retângulo do nó em [a].
  Offset _borda(Offset a, Offset b) {
    final d = b - a;
    if (d == Offset.zero) return a;
    final sx = d.dx == 0 ? double.infinity : (meio.width / 2 + 3) / d.dx.abs();
    final sy = d.dy == 0 ? double.infinity : (meio.height / 2 + 3) / d.dy.abs();
    return a + d * math.min(sx, sy);
  }

  void _ponta(Canvas canvas, Offset ponta, Offset de, Paint p) {
    final ang = math.atan2(ponta.dy - de.dy, ponta.dx - de.dx);
    canvas.drawPath(
      Path()
        ..moveTo(ponta.dx - math.cos(ang - .5) * 11, ponta.dy - math.sin(ang - .5) * 11)
        ..lineTo(ponta.dx, ponta.dy)
        ..lineTo(ponta.dx - math.cos(ang + .5) * 11, ponta.dy - math.sin(ang + .5) * 11),
      p,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    for (final l in ligacoes) {
      final a = centros[l.de]!, b = centros[l.para]!;
      final cor = c.ler(l.cor) ?? c.roxo;
      final p = Paint()
        ..color = cor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final mid = Offset.lerp(a, b, .5)!;
      final d = b - a;
      final norm = d.distance == 0 ? Offset.zero : Offset(-d.dy, d.dx) / d.distance;
      final ctrl = l.curva ? mid + norm * 36 : mid;
      final ini = _borda(a, l.curva ? ctrl : b), fim = _borda(b, l.curva ? ctrl : a);
      final path = Path()..moveTo(ini.dx, ini.dy);
      if (l.curva) {
        path.quadraticBezierTo(ctrl.dx, ctrl.dy, fim.dx, fim.dy);
      } else {
        path.lineTo(fim.dx, fim.dy);
      }
      var desenho = path;
      if (l.tracejada) {
        desenho = Path();
        for (final m in path.computeMetrics()) {
          for (var s = 0.0; s < m.length; s += 12) {
            desenho.addPath(m.extractPath(s, math.min(m.length, s + 7)), Offset.zero);
          }
        }
      }
      canvas.drawPath(desenho, p);
      _ponta(canvas, fim, l.curva ? ctrl : ini, p);
      if (l.dupla) _ponta(canvas, ini, l.curva ? ctrl : fim, p);
      if (l.rotulo != null && l.rotulo!.isNotEmpty) {
        final pos = l.curva ? Offset((ini.dx + 2 * ctrl.dx + fim.dx) / 4, (ini.dy + 2 * ctrl.dy + fim.dy) / 4) : mid;
        final tp = TextPainter(
          text: TextSpan(text: l.rotulo, style: FonteBloco.titulo.estilo(tamanho: corpo * .76, cor: cor, peso: FontWeight.w700)),
          textDirection: TextDirection.ltr,
        )..layout();
        final r = RRect.fromRectAndRadius(Rect.fromCenter(center: pos, width: tp.width + 12, height: tp.height + 4), const Radius.circular(8));
        canvas.drawRRect(r, Paint()..color = c.fundo);
        tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(_PintorDoMapa o) => o.ligacoes != ligacoes || o.c != c || o.meio != meio;
}
