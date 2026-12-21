import 'package:flutter/widgets.dart';

import '../../comum/moldura.dart';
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
        return DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(4),
            gradient: const RadialGradient(colors: [Color(0xFFF4ECD8), Color(0xFFF4ECD8), Color(0xFFE3D1AC)], stops: [0, .55, 1], radius: 1.1),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              TextoRico(texto, estilo: FonteBloco.caneta.estilo(tamanho: corpo * 26 / 17 / 1.25, cor: const Color(0xFF3B2A14))),
              if (assinatura != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextoRico(assinatura, estilo: FonteBloco.serifa.estilo(tamanho: corpo * 15 / 17, cor: const Color(0xFF6B5232), italico: FontStyle.italic)),
                ),
            ]),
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
