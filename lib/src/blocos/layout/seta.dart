import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../comum/moldura.dart';
import '../../comum/seta_mao.dart';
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
        ParametroDeBloco('posicao', TipoDeCampo.opcao, padrao: 'centro', opcoes: ['esquerda', 'centro', 'direita'], nota: 'modo entre: onde a seta fica na largura'),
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
    return SetaEntre(dupla: lerBool(b['dupla']), curva: lerBool(b['curva']), posicao: lerTexto(b['posicao']) ?? 'centro');
  }
}

/// Seta solta entre o bloco de cima e o de baixo. [posicao]: esquerda, centro
/// ou direita (na esquerda e na direita ela alinha com o texto dos blocos).
class SetaEntre extends StatelessWidget {
  const SetaEntre({super.key, this.dupla = false, this.curva = false, this.posicao = 'centro'});
  final bool dupla, curva;
  final String posicao;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final esquerda = posicao == 'esquerda', direita = posicao == 'direita';
    final largura = curva ? 52.0 : 30.0;
    return Semantics(
      label: dupla ? 'seta nos dois sentidos' : 'seta para baixo',
      child: Align(
        alignment: esquerda ? Alignment.centerLeft : (direita ? Alignment.centerRight : Alignment.center),
        heightFactor: 1,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: esquerda || direita ? 6 : 0, vertical: 2),
          child: SizedBox(
            width: largura,
            height: 46,
            child: CustomPaint(painter: _PintorSetaEntre(c.roxo, dupla, curva, direita)),
          ),
        ),
      ),
    );
  }
}

class _PintorSetaEntre extends CustomPainter {
  _PintorSetaEntre(this.cor, this.dupla, this.curva, this.espelhar);
  final Color cor;
  final bool dupla, curva, espelhar;

  @override
  void paint(Canvas canvas, Size s) {
    // Seta reta: a haste fica no meio da caixa. Curva: a haste começa e termina
    // na borda do lado oposto ao arco.
    final x = curva ? (espelhar ? s.width - 6.0 : 6.0) : s.width / 2;
    final margem = dupla ? 13.0 : 3.0;
    final ini = Offset(x, margem), fim = Offset(x, s.height - margem);
    final haste = Path()..moveTo(ini.dx, ini.dy);
    if (curva) {
      final lado = espelhar ? -1.0 : 1.0;
      haste.cubicTo(x + lado * 30, s.height * .2, x + lado * 30, s.height * .8, fim.dx, fim.dy);
    } else {
      haste.lineTo(fim.dx, fim.dy);
    }
    desenharSetaMao(canvas, haste, cor: cor, largura: 3.4, semente: dupla ? 4 : 2, pontaNoInicio: dupla, tamanhoDaPonta: 13);
  }

  @override
  bool shouldRepaint(_PintorSetaEntre o) => o.cor != cor || o.dupla != dupla || o.curva != curva || o.espelhar != espelhar;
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

  @override
  void paint(Canvas canvas, Size size) {
    for (final l in ligacoes) {
      final a = centros[l.de]!, b = centros[l.para]!;
      final cor = c.ler(l.cor) ?? c.roxo;
      final mid = Offset.lerp(a, b, .5)!;
      final d = b - a;
      final norm = d.distance == 0 ? Offset.zero : Offset(-d.dy, d.dx) / d.distance;
      final ctrl = l.curva ? mid + norm * 40 : mid;
      final ini = _borda(a, l.curva ? ctrl : b), fim = _borda(b, l.curva ? ctrl : a);
      final path = Path()..moveTo(ini.dx, ini.dy);
      if (l.curva) {
        path.quadraticBezierTo(ctrl.dx, ctrl.dy, fim.dx, fim.dy);
      } else {
        path.lineTo(fim.dx, fim.dy);
      }
      desenharSetaMao(canvas, path, cor: cor, largura: 2.8, semente: l.de.length * 7 + l.para.length * 3 + 1, pontaNoInicio: l.dupla, tracejada: l.tracejada, tamanhoDaPonta: 12);
      if (l.rotulo != null && l.rotulo!.isNotEmpty) {
        final pos = l.curva ? Offset((ini.dx + 2 * ctrl.dx + fim.dx) / 4, (ini.dy + 2 * ctrl.dy + fim.dy) / 4) : mid;
        final tp = TextPainter(
          text: TextSpan(text: l.rotulo, style: FonteBloco.titulo.estilo(tamanho: corpo * .76, cor: cor, peso: FontWeight.w700)),
          textDirection: TextDirection.ltr,
        )..layout();
        final r = RRect.fromRectAndRadius(Rect.fromCenter(center: pos, width: tp.width + 16, height: tp.height + 6), const Radius.circular(9));
        canvas.drawRRect(r, Paint()..color = c.fundo);
        canvas.drawRRect(r, Paint()..color = cor..style = PaintingStyle.stroke..strokeWidth = 1.5);
        tp.paint(canvas, pos - Offset(tp.width / 2, tp.height / 2));
      }
    }
  }

  @override
  bool shouldRepaint(_PintorDoMapa o) => o.ligacoes != ligacoes || o.c != c || o.meio != meio;
}
