import 'package:flutter/widgets.dart';

import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/bloco_view.dart';
import '../../registro/definicao.dart';

class DefLinha extends DefinicaoDeBloco {
  const DefLinha();
  @override
  String get tipo => 'linha';
  @override
  String get nome => 'Linha e colunas';
  @override
  String get grupo => 'Layout';
  @override
  String get descricao => 'Coloca blocos lado a lado. No celular, empilha (dá para desligar com quebrar: false).';
  @override
  List<String> get camposDeColunas => const ['colunas'];
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('colunas', TipoDeCampo.colunas, obrigatorio: true, nota: 'cada coluna é uma lista de blocos'),
        ParametroDeBloco('quebrar', TipoDeCampo.bool, padrao: true, nota: 'empilhar em tela estreita'),
        ParametroDeBloco('alinharV', TipoDeCampo.opcao, padrao: 'start', opcoes: ['start', 'center', 'end']),
        ParametroDeBloco('larguras', TipoDeCampo.lista, nota: 'frações das colunas, ex.: [.8, 1.2]'),
        ParametroDeBloco('gap', TipoDeCampo.numero, padrao: 14),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => LinhaDeColunas(
        colunas: [
          for (final col in lerLista(b['colunas'])) [for (final x in lerLista(col)) if (x is Map) Bloco.deJson(x)],
        ],
        quebrar: lerBool(b['quebrar'], true),
        alinharV: lerTexto(b['alinharV']) ?? 'start',
        larguras: [for (final l in lerLista(b['larguras'])) lerNumero(l) ?? 1],
        gap: lerNumero(b['gap']) ?? 14,
      );
}

class LinhaDeColunas extends StatelessWidget {
  const LinhaDeColunas({super.key, required this.colunas, this.quebrar = true, this.alinharV = 'start', this.larguras = const [], this.gap = 14});

  final List<List<Bloco>> colunas;
  final bool quebrar;
  final String alinharV;
  final List<double> larguras;
  final double gap;

  /// Abaixo disto (px), a linha empilha as colunas.
  static const larguraParaEmpilhar = 520.0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        if (quebrar && c.maxWidth < larguraParaEmpilhar) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            for (var i = 0; i < colunas.length; i++) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : gap), child: ListaDeBlocos(colunas[i])),
          ]);
        }
        final cruzado = switch (alinharV) { 'center' || 'centro' => CrossAxisAlignment.center, 'end' || 'fim' => CrossAxisAlignment.end, _ => CrossAxisAlignment.start };
        return Row(crossAxisAlignment: cruzado, children: [
          for (var i = 0; i < colunas.length; i++) ...[
            if (i > 0) SizedBox(width: gap),
            Expanded(flex: ((i < larguras.length ? larguras[i] : 1) * 100).round().clamp(1, 100000), child: ListaDeBlocos(colunas[i])),
          ],
        ]);
      });
}
