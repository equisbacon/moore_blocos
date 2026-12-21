import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../comum/moldura.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/formula_bloco.dart';
import '../../texto/texto_rico.dart';

class DefLatex extends DefinicaoDeBloco {
  const DefLatex();
  @override
  String get tipo => 'latex';
  @override
  String get nome => 'Fórmula (LaTeX)';
  @override
  String get grupo => 'Matemática';
  @override
  String get descricao => r'Expressão matemática. Em linha, basta usar $...$ dentro de qualquer texto.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('expr', TipoDeCampo.latex, obrigatorio: true),
        ParametroDeBloco('estilo', TipoDeCampo.opcao, padrao: 'simples', opcoes: ['simples', 'caixa', 'quadro', 'caderno', 'mao', 'giz'], nota: 'mao, caderno e giz usam a letra de mão das fórmulas'),
        ParametroDeBloco('legenda', TipoDeCampo.textoRico),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => BlocoLatex(
        expr: lerTexto(b['expr']) ?? '',
        estilo: lerTexto(b['estilo']) ?? 'simples',
        legenda: lerTexto(b['legenda']),
        semente: sementeDe(b.id),
      );
}

class BlocoLatex extends StatelessWidget {
  const BlocoLatex({super.key, required this.expr, this.estilo = 'simples', this.legenda, this.semente = 1});
  final String expr;
  final String estilo;
  final String? legenda;
  final int semente;

  static const _lousa = Color(0xFF26352C);
  static const _giz = Color(0xFFF4F4EC);
  static const _madeira = Color(0xFF8A5A33);

  @override
  Widget build(BuildContext context) {
    final cores = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final tamanho = corpo * 1.2;
    Widget rolar(Widget f) => SingleChildScrollView(scrollDirection: Axis.horizontal, child: Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: f));
    Widget w;
    switch (estilo) {
      case 'caixa':
        w = Moldura(fundo: cores.narracao, raio: 14, padding: const EdgeInsets.all(14), semente: semente, child: Center(child: rolar(FormulaTex(expr, tamanho: tamanho))));
      case 'quadro' || 'giz':
        final giz = estilo == 'giz';
        w = _Lousa(child: Center(child: rolar(FormulaTex(expr, tamanho: tamanho, cor: _giz, mao: giz, escuro: true))));
      case 'caderno':
        w = Transform.rotate(
          angle: -.8 * math.pi / 180,
          child: CustomPaint(
            painter: _Pauta(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              child: Center(child: rolar(FormulaTex(expr, tamanho: tamanho, cor: const Color(0xFF1F2E4A), mao: true))),
            ),
          ),
        );
      case 'mao':
        w = Center(child: rolar(FormulaTex(expr, tamanho: tamanho, mao: true, escuro: cores.escuro)));
      default:
        w = Center(child: rolar(FormulaTex(expr, tamanho: tamanho)));
        if (TracoDoBloco.pedidoMao(context)) {
          w = Moldura(borda: cores.tinta, larguraBorda: 2, raio: 10, padding: const EdgeInsets.all(12), semente: semente, child: w);
        }
    }
    if (legenda == null) return w;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      w,
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: TextoRico(legenda, alinhar: TextAlign.center, estilo: TextStyle(fontSize: corpo * 15 / 17, color: cores.suave)),
      ),
    ]);
  }
}

/// Quadro-negro com moldura de madeira.
class _Lousa extends StatelessWidget {
  const _Lousa({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          color: BlocoLatex._lousa,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: BlocoLatex._madeira, width: 8),
        ),
        padding: const EdgeInsets.all(16),
        child: child,
      );
}

/// Papel de caderno: linhas azuis claras a cada 36 px.
class _Pauta extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(6));
    canvas.drawRRect(r.shift(const Offset(0, 2)), Paint()
      ..color = const Color(0x1F000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4));
    canvas.drawRRect(r, Paint()..color = const Color(0xFFFDFCF4));
    final p = Paint()
      ..color = const Color(0x479CC3E8)
      ..strokeWidth = 1;
    for (var y = 35.5; y < size.height; y += 36) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_Pauta o) => false;
}
