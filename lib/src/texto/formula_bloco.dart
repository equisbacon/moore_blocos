import 'package:flutter/widgets.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:moore_motor/moore_motor.dart' show CoresMoore, Formula, TemaMoore, TextoMatematico;

/// Fórmula em destaque. [mao] usa a fórmula do motor (Comic Math Relief,
/// que combina com caderno e giz); se ela não entender o TeX, cai no KaTeX.
class FormulaTex extends StatelessWidget {
  const FormulaTex(this.tex, {super.key, this.tamanho = 20, this.cor, this.mao = false, this.escuro = false});

  final String tex;
  final double tamanho;
  final Color? cor;
  final bool mao;

  /// Só para [mao]: fundo escuro (giz).
  final bool escuro;

  @override
  Widget build(BuildContext context) {
    final c = cor ?? DefaultTextStyle.of(context).style.color ?? const Color(0xFF222222);
    if (mao && Formula.tentar(tex) != null) {
      final base = escuro ? CoresMoore.escuroPadrao : CoresMoore.claro;
      return TemaMoore(cores: base.copiar(texto: c), child: TextoMatematico(tex, tamanho: tamanho * 1.1));
    }
    return Math.tex(
      tex,
      mathStyle: MathStyle.display,
      textStyle: TextStyle(fontSize: tamanho, color: c),
      onErrorFallback: (e) => Text(tex, style: TextStyle(fontSize: tamanho * .8, color: c)),
    );
  }
}
