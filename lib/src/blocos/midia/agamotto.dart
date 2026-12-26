import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/ilustracoes.dart';
import '../../licao/ambiente.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class PassoDeSequencia {
  const PassoDeSequencia({this.imagem, this.rotulo = '', this.texto = ''});
  final Object? imagem;
  final String rotulo, texto;

  factory PassoDeSequencia.deJson(Map<String, Object?> m) => PassoDeSequencia(
        imagem: m['svg'] ?? m['imagem'],
        rotulo: lerTexto(m['rotulo']) ?? '',
        texto: lerTexto(m['texto']) ?? '',
      );
}

class DefAgamotto extends DefinicaoDeBloco {
  const DefAgamotto();
  @override
  String get tipo => 'agamotto';
  @override
  String get nome => 'Sequência com controle (Agamotto)';
  @override
  String get grupo => 'Mídia';
  @override
  String get descricao => 'Arraste o controle para passar de um passo ao outro, com imagem e texto de cada passo.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('passos', TipoDeCampo.lista, obrigatorio: true, nota: '{imagem|svg, rotulo, texto}[]'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => Agamotto(passos: [for (final p in lerLista(b['passos'])) PassoDeSequencia.deJson(lerMapa(p))]);
}

class Agamotto extends StatefulWidget {
  const Agamotto({super.key, required this.passos});
  final List<PassoDeSequencia> passos;

  @override
  State<Agamotto> createState() => _AgamottoState();
}

class _AgamottoState extends State<Agamotto> {
  int _i = 0;

  void _ir(int novo) {
    final n = novo.clamp(0, widget.passos.length - 1);
    if (n == _i) return;
    AmbienteDaLicao.tocar(context, Efeito.alternar);
    setState(() => _i = n);
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final n = widget.passos.length;
    if (n == 0) return const SizedBox.shrink();
    final p = widget.passos[_i];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: KeyedSubtree(key: ValueKey(_i), child: imagemOuIlustracao(context, p.imagem, proporcao: 3 / 2)),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Semantics(
        slider: true,
        label: 'Passo',
        value: '${_i + 1} de $n${p.rotulo.isEmpty ? '' : ', ${p.rotulo}'}',
        increasedValue: 'passo ${math.min(n, _i + 2)} de $n',
        decreasedValue: 'passo ${math.max(1, _i)} de $n',
        onIncrease: () => _ir(_i + 1),
        onDecrease: () => _ir(_i - 1),
        child: _Barra(passos: widget.passos, atual: _i, aoMudar: _ir, corpo: corpo),
      ),
      const SizedBox(height: 8),
      AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        child: KeyedSubtree(
          key: ValueKey('t$_i'),
          child: TextoRico(p.texto, alinhar: TextAlign.center, estilo: FonteBloco.leitura.estilo(tamanho: corpo * .96, cor: c.tinta)),
        ),
      ),
    ]);
  }
}

class _Barra extends StatelessWidget {
  const _Barra({required this.passos, required this.atual, required this.aoMudar, required this.corpo});
  final List<PassoDeSequencia> passos;
  final int atual;
  final ValueChanged<int> aoMudar;
  final double corpo;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final n = passos.length;
    return LayoutBuilder(builder: (context, caixa) {
      final w = caixa.maxWidth;
      const margem = 22.0;
      final util = w - 2 * margem;
      double xDe(int i) => n == 1 ? w / 2 : margem + util * i / (n - 1);
      int idx(double dx) => n == 1 ? 0 : ((dx - margem) / util * (n - 1)).round().clamp(0, n - 1);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => aoMudar(idx(d.localPosition.dx)),
        onHorizontalDragUpdate: (d) => aoMudar(idx(d.localPosition.dx)),
        child: SizedBox(
          height: 54,
          child: Stack(children: [
            Positioned(left: margem, right: margem, top: 14, height: 6, child: DecoratedBox(decoration: BoxDecoration(color: c.linha, borderRadius: BorderRadius.circular(3)))),
            Positioned(left: margem, width: math.max(0, xDe(atual) - margem), top: 14, height: 6, child: DecoratedBox(decoration: BoxDecoration(color: c.roxo, borderRadius: BorderRadius.circular(3)))),
            for (var i = 0; i < n; i++) ...[
              Positioned(left: xDe(i) - 5, top: 12, child: Container(width: 10, height: 10, decoration: BoxDecoration(shape: BoxShape.circle, color: i <= atual ? c.roxo : c.cartao, border: Border.all(color: c.roxo, width: 2)))),
              Positioned(
                left: xDe(i) - 32,
                width: 64,
                top: 30,
                child: Text(passos[i].rotulo, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.clip, style: FonteBloco.titulo.estilo(tamanho: corpo * .72, cor: i == atual ? c.roxoTexto : c.suave, peso: i == atual ? FontWeight.w700 : FontWeight.w500)),
              ),
            ],
            AnimatedPositioned(
              duration: const Duration(milliseconds: 140),
              curve: Curves.easeOut,
              left: xDe(atual) - 13,
              top: 7,
              child: Container(width: 26, height: 20, decoration: BoxDecoration(color: c.roxo, borderRadius: BorderRadius.circular(10), border: Border.all(color: const Color(0xFFFFFFFF), width: 2.4), boxShadow: const [BoxShadow(color: Color(0x4D000000), blurRadius: 4, offset: Offset(0, 2))])),
            ),
          ]),
        ),
      );
    });
  }
}
