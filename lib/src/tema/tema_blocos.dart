import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart';

import 'cores_blocos.dart';
import 'fontes.dart';

/// Tema dos blocos: paleta, traço padrão e fonte de leitura.
///
/// Também põe um [TemaMoore] do motor abaixo dele, no mesmo claro/escuro,
/// para os blocos `interativo` seguirem o tema sem configuração.
class TemaBlocos extends InheritedWidget {
  TemaBlocos({
    super.key,
    required this.cores,
    this.rascunho = true,
    this.leitura = FonteBloco.leitura,
    this.tamanhoTexto = 17,
    required Widget child,
  }) : super(child: TemaMoore(cores: cores.escuro ? CoresMoore.escuroPadrao : CoresMoore.claro, child: child));

  /// Tema claro ou escuro pronto.
  factory TemaBlocos.padrao({Key? key, bool escuro = false, bool rascunho = true, required Widget child}) =>
      TemaBlocos(key: key, cores: escuro ? CoresBlocos.escuroPadrao : CoresBlocos.claro, rascunho: rascunho, child: child);

  final CoresBlocos cores;

  /// Traço de mão (rascunho) nos desenhos dos blocos: bordas de caixa,
  /// sublinhados, divisores e molduras. Controles ficam limpos sempre.
  /// Padrão ligado (decisão do Leandro, 2026-12-19). `tunes.traco` muda
  /// bloco a bloco: `mao` liga, `limpo` desliga.
  final bool rascunho;

  /// Fonte do texto corrido.
  final FonteBloco leitura;

  /// Corpo do texto corrido, em px lógicos.
  final double tamanhoTexto;

  static TemaBlocos? _de(BuildContext context) => context.dependOnInheritedWidgetOfExactType<TemaBlocos>();

  /// Cores do tema mais próximo; sem tema, segue o brilho do sistema.
  static CoresBlocos coresDe(BuildContext context) {
    final t = _de(context);
    if (t != null) return t.cores;
    final escuro = (MediaQuery.maybePlatformBrightnessOf(context) ?? Brightness.light) == Brightness.dark;
    return escuro ? CoresBlocos.escuroPadrao : CoresBlocos.claro;
  }

  static bool rascunhoDe(BuildContext context) => _de(context)?.rascunho ?? true;
  static FonteBloco leituraDe(BuildContext context) => _de(context)?.leitura ?? FonteBloco.leitura;
  static double tamanhoDe(BuildContext context) => _de(context)?.tamanhoTexto ?? 17;

  /// Cópia do tema acima com outra paleta (usado por fundos e tunes).
  static Widget trocar(BuildContext context, {CoresBlocos? cores, bool? rascunho, FonteBloco? leitura, required Widget child}) {
    final t = _de(context);
    return TemaBlocos(
      cores: cores ?? coresDe(context),
      rascunho: rascunho ?? t?.rascunho ?? true,
      leitura: leitura ?? t?.leitura ?? FonteBloco.leitura,
      tamanhoTexto: t?.tamanhoTexto ?? 17,
      child: child,
    );
  }

  @override
  bool updateShouldNotify(TemaBlocos old) =>
      cores != old.cores || rascunho != old.rascunho || leitura != old.leitura || tamanhoTexto != old.tamanhoTexto;
}
