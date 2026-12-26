import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show CaixaRascunho, MarcaTextoRascunho, SublinhadoRascunho;

import '../../comum/moldura.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class DefTitulo extends DefinicaoDeBloco {
  const DefTitulo();
  @override
  String get tipo => 'titulo';
  @override
  String get nome => 'Título';
  @override
  String get grupo => 'Texto e estrutura';
  @override
  String get descricao => 'h1 a h4, com chapéu opcional. Estilos para dar cara de caderno, cartaz ou capa.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('texto', TipoDeCampo.textoRico, obrigatorio: true),
        ParametroDeBloco('nivel', TipoDeCampo.numero, padrao: 2, nota: '1 a 4'),
        ParametroDeBloco('estilo', TipoDeCampo.opcao, padrao: 'padrao', opcoes: ['padrao', 'marca', 'mao', 'giz', 'selo']),
        ParametroDeBloco('chapeu', TipoDeCampo.textoRico, nota: 'linha pequena acima, ex.: "Lição 3 · Geometria"'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => Titulo(
        texto: lerTexto(b['texto']) ?? '',
        nivel: (lerInteiro(b['nivel']) ?? 2).clamp(1, 4),
        estilo: lerTexto(b['estilo']) ?? 'padrao',
        chapeu: lerTexto(b['chapeu']),
        semente: sementeDe(b.id),
      );
}

class Titulo extends StatelessWidget {
  const Titulo({super.key, required this.texto, this.nivel = 2, this.estilo = 'padrao', this.chapeu, this.semente = 1});

  final String texto;
  final int nivel;
  final String estilo;
  final String? chapeu;
  final int semente;

  static const tamanhos = [34.0, 27.0, 21.0, 17.0];

  @override
  Widget build(BuildContext context) {
    final cores = TemaBlocos.coresDe(context);
    final mao = TracoDoBloco.de(context);
    final alinhar = DefaultTextStyle.of(context).textAlign;
    final t = tamanhos[nivel - 1];
    var e = FonteBloco.titulo.estilo(tamanho: t, cor: nivel == 4 ? cores.suave : cores.tinta, peso: FontWeight.w700, altura: 1.15);
    Widget w;
    switch (estilo) {
      case 'giz':
        e = FonteBloco.hq.estilo(tamanho: t * 1.05, cor: cores.roxoTexto, altura: 1.1).copyWith(letterSpacing: 1);
        w = TextoRico(texto, estilo: e);
      case 'selo':
        final miolo = Padding(
          padding: const EdgeInsets.fromLTRB(14, 7, 14, 4),
          child: TextoRico(texto, estilo: e.copyWith(color: cores.fundo)),
        );
        w = Transform.rotate(
          angle: -1.5 * math.pi / 180,
          child: mao ? CaixaRascunho(fundo: cores.tinta, raio: 8, semente: semente, child: miolo) : Moldura(fundo: cores.tinta, raio: 8, child: miolo),
        );
        w = _encolher(w, alinhar);
      case 'marca':
        final miolo = Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: TextoRico(texto, estilo: e));
        w = mao
            ? MarcaTextoRascunho(cor: cores.amarelo.withValues(alpha: cores.escuro ? .55 : .85), semente: semente, child: miolo)
            : CustomPaint(painter: _MarcaLimpa(cores.amarelo), child: miolo);
        w = _encolher(w, alinhar);
      case 'mao':
        w = Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: SublinhadoRascunho(cor: cores.amarelo, traco: 3, semente: semente, child: TextoRico(texto, estilo: e)),
        );
        w = _encolher(w, alinhar);
      default:
        w = TextoRico(texto, estilo: e);
    }
    final semantica = Semantics(header: true, child: w);
    if (chapeu == null) return semantica;
    return Column(
      crossAxisAlignment: _cruzado(alinhar),
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: TextoRico(chapeu, estilo: FonteBloco.titulo.estilo(tamanho: 15, cor: cores.roxoTexto, peso: FontWeight.w700)),
        ),
        semantica,
      ],
    );
  }

  /// Estilos com caixa em volta do texto ficam do tamanho do texto.
  Widget _encolher(Widget w, TextAlign? a) => Align(
        alignment: switch (a) { TextAlign.center => Alignment.center, TextAlign.right || TextAlign.end => Alignment.centerRight, _ => Alignment.centerLeft },
        child: w,
      );

  CrossAxisAlignment _cruzado(TextAlign? a) => switch (a) {
        TextAlign.center => CrossAxisAlignment.center,
        TextAlign.right || TextAlign.end => CrossAxisAlignment.end,
        _ => CrossAxisAlignment.start,
      };
}

class _MarcaLimpa extends CustomPainter {
  _MarcaLimpa(this.cor);
  final Color cor;
  @override
  void paint(Canvas canvas, Size size) =>
      canvas.drawRect(Rect.fromLTRB(0, size.height * .55, size.width, size.height * .95), Paint()..color = cor);
  @override
  bool shouldRepaint(_MarcaLimpa o) => o.cor != cor;
}
