import 'package:flutter/widgets.dart';

import '../tema/cores_blocos.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';

/// Mostra um balão flutuante perto de [global] (dica de termo, wiki).
/// Some ao tocar em qualquer lugar.
///
/// Com [construir], o conteúdo recebe a função que fecha o balão (menus).
void mostrarBalao(BuildContext context, Offset global, {String? titulo, Widget? conteudo, Widget Function(VoidCallback fechar)? construir}) {
  assert(conteudo != null || construir != null);
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  final cores = TemaBlocos.coresDe(context);
  final leitura = TemaBlocos.leituraDe(context);
  late OverlayEntry entrada;
  entrada = OverlayEntry(
    builder: (ctx) => _Balao(
      ponto: global,
      cores: cores,
      leitura: leitura,
      titulo: titulo,
      fechar: () => entrada.remove(),
      child: construir != null ? Builder(builder: (_) => construir(() => entrada.remove())) : conteudo!,
    ),
  );
  overlay.insert(entrada);
}

class _Balao extends StatelessWidget {
  const _Balao({required this.ponto, required this.cores, required this.leitura, required this.fechar, required this.child, this.titulo});

  final Offset ponto;
  final CoresBlocos cores;
  final FonteBloco leitura;
  final String? titulo;
  final VoidCallback fechar;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tela = MediaQuery.sizeOf(context);
    const largura = 280.0;
    final x = (ponto.dx - largura / 2).clamp(8.0, (tela.width - largura - 8).clamp(8.0, double.infinity));
    final embaixo = ponto.dy < tela.height * .55;
    return Stack(children: [
      Positioned.fill(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: fechar)),
      Positioned(
        left: x,
        top: embaixo ? ponto.dy + 14 : null,
        bottom: embaixo ? null : tela.height - ponto.dy + 14,
        width: largura,
        child: GestureDetector(
          onTap: fechar,
          child: Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            decoration: BoxDecoration(
              color: cores.cartao,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: cores.roxo, width: 2),
              boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 18, offset: Offset(0, 6))],
            ),
            child: DefaultTextStyle(
              style: leitura.estilo(tamanho: 15, cor: cores.tinta),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (titulo != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(titulo!, style: FonteBloco.titulo.estilo(tamanho: 17, cor: cores.roxoTexto, peso: FontWeight.w700)),
                  ),
                child,
              ]),
            ),
          ),
        ),
      ),
    ]);
  }
}
