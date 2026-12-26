import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../comum/moldura.dart';
import '../../comum/rascunho.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class DefCitacao extends DefinicaoDeBloco {
  const DefCitacao();
  @override
  String get tipo => 'citacao';
  @override
  String get nome => 'Citação';
  @override
  String get grupo => 'Destaques';
  @override
  String get descricao => 'Frase com autor. Três visuais: clássico, cartaz e manuscrito.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('texto', TipoDeCampo.textoRico, obrigatorio: true),
        ParametroDeBloco('autor', TipoDeCampo.textoRico),
        ParametroDeBloco('fonte', TipoDeCampo.textoRico, nota: 'livro, carta, ano'),
        ParametroDeBloco('estilo', TipoDeCampo.opcao, padrao: 'classica', opcoes: ['classica', 'cartaz', 'manuscrita']),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => Citacao(
        texto: lerTexto(b['texto']) ?? '',
        autor: lerTexto(b['autor']),
        fonte: lerTexto(b['fonte']),
        estilo: lerTexto(b['estilo']) ?? 'classica',
        semente: sementeDe(b.id),
      );
}

class Citacao extends StatelessWidget {
  const Citacao({super.key, required this.texto, this.autor, this.fonte, this.estilo = 'classica', this.semente = 1});
  final String texto;
  final String? autor, fonte;
  final String estilo;
  final int semente;

  String? get _assinatura => autor == null ? fonte : (fonte == null ? autor : '$autor, $fonte');

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final assinatura = _assinatura;
    switch (estilo) {
      case 'cartaz':
        return Moldura(
          fundo: c.tinta,
          raio: 18,
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
          semente: semente,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            TextoRico(texto, alinhar: TextAlign.center, estilo: FonteBloco.titulo.estilo(tamanho: corpo * 25 / 17, cor: c.fundo, peso: FontWeight.w700, altura: 1.2)),
            if (assinatura != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: TextoRico(assinatura, alinhar: TextAlign.center, estilo: TextStyle(fontWeight: FontWeight.w700, fontSize: corpo * 15 / 17, color: c.amarelo)),
              ),
          ]),
        );
      case 'manuscrita':
        // Bilhete em papel rasgado, com fita e sombra: sem degradê de "pergaminho".
        return Padding(
          padding: const EdgeInsets.fromLTRB(4, 12, 4, 8),
          child: Transform.rotate(
            angle: ((semente % 5) - 2) * .004,
            child: CustomPaint(
              painter: _PintorDoBilhete(semente),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  TextoRico(texto, estilo: FonteBloco.caneta.estilo(tamanho: corpo * 26 / 17 / 1.25, cor: const Color(0xFF2B2A33))),
                  if (assinatura != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: TextoRico(assinatura, estilo: FonteBloco.serifa.estilo(tamanho: corpo * 15 / 17, cor: const Color(0xFF5C5560), italico: FontStyle.italic)),
                    ),
                ]),
              ),
            ),
          ),
        );
      default:
        return Stack(clipBehavior: Clip.none, children: [
          Positioned(
            left: 0,
            top: -22,
            child: Text('\u201C', style: FonteBloco.serifa.estilo(tamanho: 96, cor: c.roxo, peso: FontWeight.w700, altura: 1)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(54, 8, 0, 8),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              TextoRico(texto, estilo: FonteBloco.titulo.estilo(tamanho: corpo * 21 / 17, cor: c.tinta, peso: FontWeight.w600, italico: FontStyle.italic, altura: 1.45)),
              if (assinatura != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: TextoRico(assinatura, estilo: TextStyle(fontWeight: FontWeight.w700, fontSize: corpo * 15 / 17, color: c.suave)),
                ),
            ]),
          ),
        ]);
    }
  }
}

/// Folha rasgada em cima e embaixo, com sombra curta e um pedaço de fita.
class _PintorDoBilhete extends CustomPainter {
  _PintorDoBilhete(this.semente);
  final int semente;

  Path _folha(Size s) {
    final r = math.Random(semente);
    final pts = <Offset>[];
    double j(double amp) => (r.nextDouble() - .5) * 2 * amp;
    // Topo (rasgado), direita, fundo (rasgado) e esquerda, a cada ~7 px.
    for (var x = 0.0; x < s.width; x += 7) {
      pts.add(Offset(x, 6 + j(2.6)));
    }
    for (var y = 6.0; y < s.height - 6; y += 14) {
      pts.add(Offset(s.width - 1 + j(1.2), y));
    }
    for (var x = s.width; x > 0; x -= 7) {
      pts.add(Offset(x, s.height - 6 + j(3.2)));
    }
    for (var y = s.height - 6; y > 6; y -= 14) {
      pts.add(Offset(1 + j(1.2), y));
    }
    return Path()..addPolygon(pts, true);
  }

  @override
  void paint(Canvas canvas, Size s) {
    final folha = _folha(s);
    canvas.drawPath(folha.shift(const Offset(2, 3.5)), Paint()..color = const Color(0x26000000));
    canvas.drawPath(folha, Paint()..color = const Color(0xFFFAF6EC));
    // Linhas de caderno bem fracas, só para dar chão à letra.
    final pauta = Paint()..color = const Color(0x1F5B6B9A)..strokeWidth = 1;
    canvas.save();
    canvas.clipPath(folha);
    for (var y = 40.0; y < s.height - 10; y += 30) {
      canvas.drawLine(Offset(0, y), Offset(s.width, y), pauta);
    }
    canvas.restore();
    // Fita no topo.
    canvas.save();
    canvas.translate(s.width / 2, 8);
    canvas.rotate(-.05);
    final fita = tremer(Path()..addRect(Rect.fromCenter(center: Offset.zero, width: 74, height: 22)), amp: .5, semente: semente);
    canvas.drawPath(fita, Paint()..color = const Color(0x99F1C24A));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PintorDoBilhete o) => o.semente != semente;
}
