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
import 'acordeao.dart';

class DefAbas extends DefinicaoDeBloco {
  const DefAbas();
  @override
  String get tipo => 'abas';
  @override
  String get nome => 'Abas';
  @override
  String get grupo => 'Interação simples';
  @override
  String get descricao => 'Mesmo assunto em versões lado a lado: níveis, jeitos de resolver, antes e depois.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('abas', TipoDeCampo.lista, obrigatorio: true, nota: '{titulo, blocos}[]'),
      ];

  @override
  Iterable<Bloco> filhos(Bloco b) => blocosDosItens(b, 'abas');

  @override
  Widget construir(BuildContext context, Bloco b) => Abas(
        titulos: [for (final i in lerLista(b['abas'])) lerTexto(lerMapa(i)['titulo']) ?? ''],
        conteudos: [for (final i in lerLista(b['abas'])) blocosDoItem(i)],
        semente: sementeDe(b.id),
      );
}

class Abas extends StatefulWidget {
  const Abas({super.key, required this.titulos, required this.conteudos, this.semente = 1});
  final List<String> titulos;
  final List<List<Bloco>> conteudos;
  final int semente;

  @override
  State<Abas> createState() => _AbasState();
}

class _AbasState extends State<Abas> {
  int _atual = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.titulos.isEmpty) return const SizedBox.shrink();
    final cores = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final atual = _atual.clamp(0, widget.titulos.length - 1);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (var i = 0; i < widget.titulos.length; i++)
          Semantics(
            button: true,
            selected: i == atual,
            child: GestureDetector(
              onTap: () {
                if (i == atual) return;
                AmbienteDaLicao.tocar(context, Efeito.alternar);
                setState(() => _atual = i);
              },
              child: Moldura(
                fundo: i == atual ? cores.roxo : cores.cartao,
                borda: i == atual ? cores.roxo : cores.linha,
                raio: 20,
                semente: widget.semente + i,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(widget.titulos[i], style: FonteBloco.titulo.estilo(tamanho: corpo * .9, cor: i == atual ? const Color(0xFFFFFFFF) : cores.tinta, peso: FontWeight.w700)),
              ),
            ),
          ),
      ]),
      Padding(
        padding: const EdgeInsets.only(top: 12),
        child: AnimatedSize(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.topCenter,
          child: ListaDeBlocos(widget.conteudos[atual], key: ValueKey('aba$atual')),
        ),
      ),
    ]);
  }
}
