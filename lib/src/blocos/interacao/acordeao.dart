import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/moldura.dart';
import '../../licao/ambiente.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/bloco_view.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';

/// Blocos dentro de `itens[].blocos` ou `abas[].blocos`.
Iterable<Bloco> blocosDosItens(Bloco b, String campo) sync* {
  for (final i in lerLista(b.dados[campo])) {
    for (final x in lerLista(lerMapa(i)['blocos'])) {
      if (x is Map) yield Bloco.deJson(x);
    }
  }
}

List<Bloco> blocosDoItem(Object? item) => [
      for (final x in lerLista(lerMapa(item)['blocos']))
        if (x is Map) Bloco.deJson(x),
    ];

class DefAcordeao extends DefinicaoDeBloco {
  const DefAcordeao();
  @override
  String get tipo => 'acordeao';
  @override
  String get nome => 'Acordeão e spoiler';
  @override
  String get grupo => 'Interação simples';
  @override
  String get descricao => 'Seções que abrem e fecham. O estilo spoiler esconde resposta ou final de história.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('itens', TipoDeCampo.lista, obrigatorio: true, nota: '{titulo, blocos}[]'),
        ParametroDeBloco('estilo', TipoDeCampo.opcao, padrao: 'padrao', opcoes: ['padrao', 'spoiler']),
      ];

  @override
  Iterable<Bloco> filhos(Bloco b) => blocosDosItens(b, 'itens');

  @override
  Widget construir(BuildContext context, Bloco b) => Acordeao(
        titulos: [for (final i in lerLista(b['itens'])) lerTexto(lerMapa(i)['titulo']) ?? ''],
        conteudos: [for (final i in lerLista(b['itens'])) blocosDoItem(i)],
        spoiler: lerTexto(b['estilo']) == 'spoiler',
        semente: sementeDe(b.id),
      );
}

class Acordeao extends StatefulWidget {
  const Acordeao({super.key, required this.titulos, required this.conteudos, this.spoiler = false, this.semente = 1});
  final List<String> titulos;
  final List<List<Bloco>> conteudos;
  final bool spoiler;
  final int semente;

  @override
  State<Acordeao> createState() => _AcordeaoState();
}

class _AcordeaoState extends State<Acordeao> {
  final _abertos = <int>{};

  void _alternar(int i) {
    AmbienteDaLicao.tocar(context, Efeito.alternar);
    setState(() => _abertos.contains(i) ? _abertos.remove(i) : _abertos.add(i));
  }

  @override
  Widget build(BuildContext context) {
    final cores = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < widget.titulos.length; i++)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
          child: Moldura(
            fundo: cores.cartao,
            borda: cores.linha,
            raio: 14,
            semente: widget.semente + i,
            child: Semantics(
              button: true,
              expanded: _abertos.contains(i),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => _alternar(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      Expanded(child: Text(widget.titulos[i], style: FonteBloco.titulo.estilo(tamanho: corpo * 1.05, cor: cores.tinta, peso: FontWeight.w700))),
                      AnimatedRotation(
                        turns: _abertos.contains(i) ? .5 : 0,
                        duration: const Duration(milliseconds: 180),
                        child: Text('▾', style: TextStyle(fontSize: corpo, color: cores.roxoTexto)),
                      ),
                    ]),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOut,
                      alignment: Alignment.topCenter,
                      child: _abertos.contains(i)
                          ? Padding(padding: const EdgeInsets.only(top: 10), child: ListaDeBlocos(widget.conteudos[i]))
                          : widget.spoiler
                              ? Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Container(
                                    height: 34,
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(color: cores.tinta, borderRadius: BorderRadius.circular(8)),
                                    child: Text('toque para revelar', style: FonteBloco.mao.estilo(tamanho: corpo * .9, cor: cores.fundo)),
                                  ),
                                )
                              : const SizedBox(width: double.infinity),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        ),
    ]);
  }
}
