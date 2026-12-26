import 'package:flutter/widgets.dart';

import '../../tema/cores_blocos.dart';
import '../../tema/fontes.dart';
import '../../texto/texto_rico.dart';

/// Paleta de uma raridade: [claro] e [escuro] formam o degradê da moldura.
class RaridadeDaCarta {
  const RaridadeDaCarta(this.rotulo, this.estrelas, this.claro, this.escuro);
  final String rotulo;
  final int estrelas;
  final Color claro, escuro;

  static RaridadeDaCarta de(String? texto) {
    final t = (texto ?? 'rara').toLowerCase().replaceAll(RegExp('[éê]'), 'e').replaceAll('á', 'a').trim();
    return switch (t) {
      'comum' => const RaridadeDaCarta('comum', 1, Color(0xFFC3CAD3), Color(0xFF6B7482)),
      'epica' => const RaridadeDaCarta('épica', 3, Color(0xFFC59BFF), Color(0xFF6A2DD1)),
      'lendaria' => const RaridadeDaCarta('lendária', 4, Color(0xFFFFE08A), Color(0xFFB5790A)),
      _ => const RaridadeDaCarta('rara', 2, Color(0xFF7BBBFF), Color(0xFF1E5FB5)),
    };
  }
}

/// Carta colecionável: moldura em degradê, janela da arte com brilho,
/// faixa de tipo, caixa de texto, barras de atributo e estrelas.
class CartaColecionavel extends StatelessWidget {
  const CartaColecionavel({
    super.key,
    required this.cores,
    required this.nome,
    required this.raridade,
    this.arte,
    this.inicial = '?',
    this.datas,
    this.texto,
    this.atributos = const [],
  });

  final CoresBlocos cores;
  final String nome, inicial;
  final RaridadeDaCarta raridade;

  /// Imagem da arte; sem ela aparece a inicial grande.
  final ImageProvider? arte;
  final String? datas, texto;
  final List<(String, double)> atributos;

  @override
  Widget build(BuildContext context) {
    final r = raridade;
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final papel = Color.alphaBlend(r.claro.withValues(alpha: .16), cores.cartao);
    final tinta = cores.tinta;
    final suave = cores.suave;
    final tituloFonte = FonteBloco.titulo;

    Widget faixa(Widget filho, {EdgeInsets padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 5)}) => Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: r.escuro, width: 1.6),
            gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [r.claro.withValues(alpha: .55), papel]),
          ),
          child: filho,
        );

    final estrelas = Text('★' * r.estrelas + '☆' * (4 - r.estrelas), style: TextStyle(fontSize: corpo * .8, color: r.escuro, letterSpacing: 1));

    final janela = AspectRatio(
      aspectRatio: 1.12,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: r.escuro, width: 3),
          gradient: RadialGradient(center: const Alignment(0, -.2), radius: 1, colors: [r.claro, r.escuro.withValues(alpha: .85)]),
          boxShadow: [BoxShadow(color: r.escuro.withValues(alpha: .35), blurRadius: 6, offset: const Offset(0, 2))],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: Stack(fit: StackFit.expand, children: [
            if (arte != null)
              Image(image: arte!, fit: BoxFit.cover, alignment: const Alignment(0, -.2))
            else
              Center(child: Text(inicial, style: tituloFonte.estilo(tamanho: 96, cor: const Color(0xFFFFFFFF).withValues(alpha: .9), peso: FontWeight.w700, altura: 1))),
            // Brilho holográfico: faixa diagonal clara cruzando a arte.
            IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: const Alignment(-1, -1),
                    end: const Alignment(1, 1),
                    stops: const [0, .38, .5, .62, 1],
                    colors: [
                      const Color(0x00FFFFFF),
                      const Color(0x00FFFFFF),
                      const Color(0x55FFFFFF),
                      const Color(0x00FFFFFF),
                      const Color(0x22FFFFFF),
                    ],
                  ),
                ),
              ),
            ),
          ]),
        ),
      ),
    );

    Widget atributo((String, double) a) => Padding(
          padding: const EdgeInsets.only(top: 7),
          child: Row(children: [
            SizedBox(width: 92, child: Text(a.$1, maxLines: 1, overflow: TextOverflow.ellipsis, style: tituloFonte.estilo(tamanho: corpo * .8, cor: tinta, peso: FontWeight.w700))),
            Expanded(
              child: LayoutBuilder(builder: (context, k) {
                final w = k.maxWidth;
                return SizedBox(
                  height: 12,
                  child: Stack(children: [
                    Container(decoration: BoxDecoration(color: tinta.withValues(alpha: .12), borderRadius: BorderRadius.circular(6), border: Border.all(color: r.escuro.withValues(alpha: .5)))),
                    Container(
                      width: w * a.$2 / 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(6),
                        gradient: LinearGradient(colors: [r.claro, r.escuro]),
                      ),
                    ),
                    for (final t in [.25, .5, .75]) Positioned(left: w * t, top: 2, bottom: 2, child: Container(width: 1, color: const Color(0x55FFFFFF))),
                  ]),
                );
              }),
            ),
            const SizedBox(width: 8),
            Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(shape: BoxShape.circle, color: r.escuro, border: Border.all(color: r.claro, width: 2)),
              child: Text('${a.$2.round()}', style: tituloFonte.estilo(tamanho: corpo * .72, cor: const Color(0xFFFFFFFF), peso: FontWeight.w700, altura: 1)),
            ),
          ]),
        );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 340),
        child: Container(
          padding: const EdgeInsets.all(9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [r.claro, r.escuro, r.claro, r.escuro]),
            boxShadow: [
              BoxShadow(color: r.escuro.withValues(alpha: .45), blurRadius: 16, offset: const Offset(0, 8)),
              const BoxShadow(color: Color(0x33000000), offset: Offset(2, 3)),
            ],
          ),
          child: Container(
            padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
            decoration: BoxDecoration(
              color: papel,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: r.escuro, width: 2),
            ),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              faixa(Row(children: [
                Expanded(child: Text(nome, maxLines: 1, overflow: TextOverflow.ellipsis, style: tituloFonte.estilo(tamanho: corpo * 1.1, cor: tinta, peso: FontWeight.w700))),
                const SizedBox(width: 6),
                estrelas,
              ])),
              const SizedBox(height: 8),
              janela,
              const SizedBox(height: 8),
              faixa(
                Row(children: [
                  Text(r.rotulo.toUpperCase(), style: tituloFonte.estilo(tamanho: corpo * .68, cor: r.escuro, peso: FontWeight.w700)),
                  if (datas != null) ...[
                    Text('  ·  ', style: TextStyle(fontSize: corpo * .75, color: suave)),
                    Expanded(child: Text(datas!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: corpo * .78, color: suave))),
                  ],
                ]),
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              ),
              if (texto != null)
                Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: tinta.withValues(alpha: .05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: r.escuro.withValues(alpha: .55), width: 1.4),
                  ),
                  child: TextoRico(texto!, estilo: TextStyle(fontSize: corpo * .88, fontStyle: FontStyle.italic, height: 1.35)),
                ),
              if (atributos.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Column(children: [for (final a in atributos) atributo(a)])),
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(children: [
                  Text('MOORE LEARNING', style: tituloFonte.estilo(tamanho: corpo * .55, cor: suave, peso: FontWeight.w700)),
                  const Spacer(),
                  Text('✦ ${r.rotulo}', style: tituloFonte.estilo(tamanho: corpo * .6, cor: r.escuro, peso: FontWeight.w700)),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}
