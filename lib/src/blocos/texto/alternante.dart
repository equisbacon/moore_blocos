import 'package:flutter/widgets.dart';

import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class DefAlternante extends DefinicaoDeBloco {
  const DefAlternante();
  @override
  String get tipo => 'alternante';
  @override
  String get nome => 'Lista alternante';
  @override
  String get grupo => 'Texto e estrutura';
  @override
  String get descricao => 'Itens que alternam de lado de uma linha central (zigue-zague). Em telas estreitas todos ficam do mesmo lado.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('itens', TipoDeCampo.lista, obrigatorio: true, nota: '{titulo, texto, icone?}[]'),
        ParametroDeBloco('estilo', TipoDeCampo.opcao, padrao: 'linha-do-tempo', opcoes: ['linha-do-tempo', 'icones']),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => ListaAlternante(
        itens: [
          for (final i in lerLista(b['itens']))
            ItemAlternante(
              titulo: lerTexto(lerMapa(i)['titulo']) ?? '',
              texto: lerTexto(lerMapa(i)['texto']) ?? '',
              icone: lerTexto(lerMapa(i)['icone']),
            ),
        ],
        icones: lerTexto(b['estilo']) == 'icones',
      );
}

class ItemAlternante {
  const ItemAlternante({this.titulo = '', this.texto = '', this.icone});
  final String titulo, texto;
  final String? icone;
}

class ListaAlternante extends StatelessWidget {
  const ListaAlternante({super.key, required this.itens, this.icones = false});
  final List<ItemAlternante> itens;
  final bool icones;

  @override
  Widget build(BuildContext context) {
    final cores = TemaBlocos.coresDe(context);
    final base = DefaultTextStyle.of(context).style;
    final corpo = base.fontSize ?? 17;
    return LayoutBuilder(builder: (context, k) {
      final largo = k.maxWidth >= 460;
      final marcador = icones ? 34.0 : 16.0;
      Widget texto(ItemAlternante i, {required bool direita}) {
        final alinhar = largo ? (direita ? TextAlign.left : TextAlign.right) : TextAlign.left;
        return Column(
          crossAxisAlignment: largo && !direita ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (i.titulo.isNotEmpty)
              Text(i.titulo, textAlign: alinhar, style: FonteBloco.titulo.estilo(tamanho: corpo * 1.1, cor: cores.roxoTexto, peso: FontWeight.w700)),
            if (i.texto.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2), child: TextoRico(i.texto, alinhar: alinhar)),
          ],
        );
      }

      Widget ponto(ItemAlternante i, int n) {
        if (!icones) {
          return Container(width: marcador, height: marcador, margin: const EdgeInsets.only(top: 4), decoration: BoxDecoration(color: cores.roxo, shape: BoxShape.circle, border: Border.all(color: cores.fundo, width: 3)));
        }
        return Container(
          width: marcador,
          height: marcador,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: cores.roxo, shape: BoxShape.circle),
          child: Text(i.icone ?? '${n + 1}', style: FonteBloco.titulo.estilo(tamanho: 15, cor: const Color(0xFFFFFFFF), peso: FontWeight.w700, altura: 1)),
        );
      }

      return Column(children: [
        for (var n = 0; n < itens.length; n++)
          IntrinsicHeight(
            child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (largo) Expanded(child: n.isEven ? Padding(padding: const EdgeInsets.only(bottom: 16), child: texto(itens[n], direita: false)) : const SizedBox()),
              SizedBox(
                width: marcador + 16,
                child: Column(children: [
                  ponto(itens[n], n),
                  if (n < itens.length - 1) Expanded(child: Container(width: 2, margin: const EdgeInsets.symmetric(vertical: 2), color: cores.linha)),
                ]),
              ),
              Expanded(
                child: (!largo || n.isOdd)
                    ? Padding(padding: const EdgeInsets.only(bottom: 16), child: texto(itens[n], direita: true))
                    : const SizedBox(),
              ),
            ]),
          ),
      ]);
    });
  }
}
