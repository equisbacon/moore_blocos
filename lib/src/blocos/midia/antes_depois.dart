import 'package:flutter/widgets.dart';

import '../../comum/icones.dart';
import '../../comum/ilustracoes.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class DefAntesDepois extends DefinicaoDeBloco {
  const DefAntesDepois();
  @override
  String get tipo => 'antesDepois';
  @override
  String get nome => 'Antes e depois';
  @override
  String get grupo => 'Mídia';
  @override
  String get descricao => 'Duas imagens sobrepostas e uma divisória para arrastar.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('antes', TipoDeCampo.qualquer, obrigatorio: true, nota: 'asset ou ilustração [nome, variante]'),
        ParametroDeBloco('depois', TipoDeCampo.qualquer, obrigatorio: true),
        ParametroDeBloco('rotuloAntes', TipoDeCampo.texto),
        ParametroDeBloco('rotuloDepois', TipoDeCampo.texto),
        ParametroDeBloco('legenda', TipoDeCampo.texto),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => AntesDepois(
        antes: b['antes'],
        depois: b['depois'],
        rotuloAntes: lerTexto(b['rotuloAntes']),
        rotuloDepois: lerTexto(b['rotuloDepois']),
        legenda: lerTexto(b['legenda']),
      );
}

class AntesDepois extends StatefulWidget {
  const AntesDepois({super.key, required this.antes, required this.depois, this.rotuloAntes, this.rotuloDepois, this.legenda, this.semente = 1});
  final Object? antes, depois;
  final String? rotuloAntes, rotuloDepois, legenda;
  final int semente;

  @override
  State<AntesDepois> createState() => _AntesDepoisState();
}

class _AntesDepoisState extends State<AntesDepois> {
  double _f = .5;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    Widget rotulo(String? t, Alignment a) => t == null
        ? const SizedBox.shrink()
        : Align(
            alignment: a,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: DecoratedBox(
                decoration: BoxDecoration(color: const Color(0xB3000000), borderRadius: BorderRadius.circular(8)),
                child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), child: Text(t, style: FonteBloco.titulo.estilo(tamanho: corpo * .78, cor: const Color(0xFFFFFFFF), peso: FontWeight.w700))),
              ),
            ),
          );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: Semantics(
            slider: true,
            label: 'Divisória entre ${widget.rotuloAntes ?? 'antes'} e ${widget.rotuloDepois ?? 'depois'}',
            value: '${(_f * 100).round()}%',
            increasedValue: '${((_f + .1).clamp(0, 1) * 100).round()}%',
            decreasedValue: '${((_f - .1).clamp(0, 1) * 100).round()}%',
            onIncrease: () => setState(() => _f = (_f + .1).clamp(0, 1).toDouble()),
            onDecrease: () => setState(() => _f = (_f - .1).clamp(0, 1).toDouble()),
            child: LayoutBuilder(builder: (context, caixa) {
              final w = caixa.maxWidth;
              void mover(double dx) => setState(() => _f = (dx / w).clamp(0, 1).toDouble());
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: (d) => mover(d.localPosition.dx),
                onHorizontalDragUpdate: (d) => mover(d.localPosition.dx),
                onTapDown: (d) => mover(d.localPosition.dx),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(children: [
                    imagemOuIlustracao(context, widget.depois, fit: BoxFit.cover),
                    Positioned.fill(
                      child: ClipRect(
                        clipper: _Recorte(_f),
                        child: imagemOuIlustracao(context, widget.antes, fit: BoxFit.cover),
                      ),
                    ),
                    Positioned.fill(child: rotulo(widget.rotuloDepois, Alignment.topRight)),
                    Positioned.fill(child: ClipRect(clipper: _Recorte(_f), child: rotulo(widget.rotuloAntes, Alignment.topLeft))),
                    Positioned(
                      left: _f * w - 16,
                      top: 0,
                      bottom: 0,
                      width: 32,
                      child: Stack(alignment: Alignment.center, children: [
                        Container(width: 3, color: const Color(0xFFFFFFFF)),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(shape: BoxShape.circle, color: c.roxo, border: Border.all(color: const Color(0xFFFFFFFF), width: 3), boxShadow: const [BoxShadow(color: Color(0x4D000000), blurRadius: 6)]),
                          alignment: Alignment.center,
                          child: const IconeDesenhado(TipoDeIcone.setas, tamanho: 20),
                        ),
                      ]),
                    ),
                  ]),
                ),
              );
            }),
          ),
        ),
      ),
      if (widget.legenda != null && widget.legenda!.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: TextoRico(widget.legenda, alinhar: TextAlign.center, estilo: FonteBloco.mao.estilo(tamanho: corpo * .88, cor: c.suave)),
        ),
    ]);
  }
}

class _Recorte extends CustomClipper<Rect> {
  _Recorte(this.f);
  final double f;

  @override
  Rect getClip(Size s) => Rect.fromLTWH(0, 0, s.width * f, s.height);

  @override
  bool shouldReclip(_Recorte o) => o.f != f;
}

