import 'package:flutter/widgets.dart';

import '../../comum/pata.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class DefLista extends DefinicaoDeBloco {
  const DefLista();
  @override
  String get tipo => 'lista';
  @override
  String get nome => 'Lista';
  @override
  String get grupo => 'Texto e estrutura';
  @override
  String get descricao => 'Lista com marcador ou numerada. Os itens aceitam formatação em linha.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('itens', TipoDeCampo.lista, obrigatorio: true, nota: 'texto rico[]'),
        ParametroDeBloco('estilo', TipoDeCampo.opcao, padrao: 'bolinha', opcoes: ['bolinha', 'numerada', 'circulo', 'letra', 'pata', 'mao'], nota: 'pata usa a patinha do Moore'),
        ParametroDeBloco('inicio', TipoDeCampo.numero, padrao: 1, nota: 'primeiro número das listas numeradas'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => Lista(
        itens: [for (final i in lerLista(b['itens'])) lerTexto(i) ?? ''],
        estilo: lerTexto(b['estilo']) ?? 'bolinha',
        inicio: lerInteiro(b['inicio']) ?? 1,
      );
}

class Lista extends StatelessWidget {
  const Lista({super.key, required this.itens, this.estilo = 'bolinha', this.inicio = 1});
  final List<String> itens;
  final String estilo;
  final int inicio;

  @override
  Widget build(BuildContext context) {
    final cores = TemaBlocos.coresDe(context);
    final base = DefaultTextStyle.of(context).style;
    final corpo = base.fontSize ?? 17;
    final mao = estilo == 'mao';
    final estiloItem = mao ? FonteBloco.caneta.estilo(tamanho: corpo * 1.0, cor: cores.tinta) : null;
    final linha = corpo * (base.height ?? 1.55);
    Widget marcador(int i) {
      final n = i + inicio;
      switch (estilo) {
        case 'numerada':
          return SizedBox(width: 26, child: Text('$n.', style: base.copyWith(fontWeight: FontWeight.w700, color: cores.roxoTexto)));
        case 'letra':
          return SizedBox(width: 26, child: Text('${String.fromCharCode(96 + (n - 1) % 26 + 1)}.', style: base.copyWith(fontWeight: FontWeight.w700, color: cores.roxoTexto)));
        case 'circulo':
          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: cores.roxo, shape: BoxShape.circle),
              child: Text('$n', style: FonteBloco.titulo.estilo(tamanho: 15, cor: const Color(0xFFFFFFFF), peso: FontWeight.w700, altura: 1)),
            ),
          );
        case 'pata':
          return Padding(
            padding: EdgeInsets.only(right: 10, top: (linha - 20) / 2),
            child: Patinha(cor: cores.verdeTexto),
          );
        case 'mao':
          return Text('→ ', style: estiloItem!.copyWith(color: cores.roxoTexto));
        default:
          return SizedBox(
            width: 26,
            height: linha,
            child: Align(
              alignment: const Alignment(-.5, 0),
              child: Container(width: 7, height: 7, decoration: BoxDecoration(color: cores.roxo, shape: BoxShape.circle)),
            ),
          );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < itens.length; i++)
          Padding(
            padding: EdgeInsets.only(bottom: i == itens.length - 1 ? 0 : (estilo == 'circulo' ? 10 : 6)),
            child: Row(
              crossAxisAlignment: estilo == 'circulo' ? CrossAxisAlignment.center : CrossAxisAlignment.start,
              children: [marcador(i), Expanded(child: TextoRico(itens[i], estilo: estiloItem))],
            ),
          ),
      ],
    );
  }
}
