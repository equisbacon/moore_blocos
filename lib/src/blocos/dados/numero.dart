import 'package:flutter/widgets.dart';

import '../../comum/numeros.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class DefNumero extends DefinicaoDeBloco {
  const DefNumero();
  @override
  String get tipo => 'numero';
  @override
  String get nome => 'Número grande';
  @override
  String get grupo => 'Dados';
  @override
  String get descricao => 'Destaca um ou mais números, com contagem animada quando aparece na tela.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('itens', TipoDeCampo.lista, obrigatorio: true, nota: '{valor, rotulo, prefixo?, sufixo?, casas?}[]'),
        ParametroDeBloco('contar', TipoDeCampo.bool, padrao: true, nota: 'false mostra o valor final sem animar'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => NumeroGrande(
        itens: [for (final i in lerLista(b['itens'])) ItemDeNumero.deJson(lerMapa(i))],
        contar: lerBool(b['contar'], true),
      );
}

class ItemDeNumero {
  const ItemDeNumero({required this.valor, this.rotulo, this.prefixo = '', this.sufixo = '', this.casas});
  final double valor;
  final String? rotulo;
  final String prefixo, sufixo;
  final int? casas;

  factory ItemDeNumero.deJson(Map<String, Object?> m) => ItemDeNumero(
        valor: lerNumero(m['valor']) ?? 0,
        rotulo: lerTexto(m['rotulo']),
        prefixo: lerTexto(m['prefixo']) ?? '',
        sufixo: lerTexto(m['sufixo']) ?? '',
        casas: lerInteiro(m['casas']),
      );
}

class NumeroGrande extends StatefulWidget {
  const NumeroGrande({super.key, required this.itens, this.contar = true});
  final List<ItemDeNumero> itens;
  final bool contar;

  @override
  State<NumeroGrande> createState() => _NumeroGrandeState();
}

class _NumeroGrandeState extends State<NumeroGrande> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  bool _iniciou = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciou) return;
    _iniciou = true;
    final reduz = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.contar && !reduz) {
      _c.forward();
    } else {
      _c.value = 1;
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    return LayoutBuilder(builder: (context, caixa) {
      final n = widget.itens.length;
      // Até três por linha em tela de celular; o resto desce.
      final porLinha = caixa.maxWidth < 360 ? (n >= 2 ? 2 : 1) : (n >= 3 ? 3 : n.clamp(1, 3));
      final largura = n == 0 ? caixa.maxWidth : (caixa.maxWidth - 16.0 * (porLinha - 1)) / porLinha;
      return AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeOutCubic.transform(_c.value);
          return Wrap(alignment: WrapAlignment.center, spacing: 16, runSpacing: 16, children: [
            for (final i in widget.itens)
              SizedBox(
                width: largura.clamp(90, caixa.maxWidth),
                child: Semantics(
                  label: '${i.prefixo}${formatarNumero(i.valor, casas: i.casas ?? casasDe(i.valor))}${i.sufixo}${i.rotulo == null ? '' : ' ${i.rotulo}'}',
                  child: ExcludeSemantics(
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${i.prefixo}${formatarNumero(i.valor * t, casas: i.casas ?? casasDe(i.valor))}${i.sufixo}',
                          style: FonteBloco.titulo.estilo(tamanho: corpo * 2.7, cor: c.roxoTexto, peso: FontWeight.w700, altura: 1.05),
                        ),
                      ),
                      if (i.rotulo != null) ...[
                        const SizedBox(height: 4),
                        TextoRico(i.rotulo, alinhar: TextAlign.center, estilo: FonteBloco.leitura.estilo(tamanho: corpo * .86, cor: c.suave, peso: FontWeight.w700)),
                      ],
                    ]),
                  ),
                ),
              ),
          ]);
        },
      );
    });
  }
}
