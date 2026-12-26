import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../comum/moldura.dart';
import '../modelo/bloco.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';

/// Aplica os tunes gerais em volta de qualquer bloco.
///
/// Ordem: fonte, alinhamento do texto e cor ficam por dentro (o bloco lê
/// do contexto); fundo e sombra fazem uma caixa; depois giro, opacidade,
/// largura (com alinhar) e o espaço acima e abaixo.
class EnvoltorioDeTunes extends StatelessWidget {
  const EnvoltorioDeTunes({super.key, required this.tunes, required this.child, this.semente = 1});

  final Tunes tunes;
  final Widget child;
  final int semente;

  @override
  Widget build(BuildContext context) {
    final t = tunes;
    if (t.vazios) return child;
    var w = child;
    final cores = TemaBlocos.coresDe(context);

    // Cor de destaque: troca o roxo do bloco (botões, linhas, ícones).
    final destaque = cores.ler(t.cor);
    if (destaque != null) {
      final filho = w;
      w = Builder(
        builder: (context) => TemaBlocos.trocar(
          context,
          cores: cores.copiar(roxo: destaque, roxoTexto: destaque, linha: destaque),
          child: filho,
        ),
      );
    }

    final fonte = FonteBloco.porNome(t.fonte);
    final alinhar = switch (t.alinhar) {
      'centro' => TextAlign.center,
      'direita' => TextAlign.right,
      'esquerda' => TextAlign.left,
      _ => null,
    };
    if (fonte != null || alinhar != null) {
      final base = DefaultTextStyle.of(context).style;
      w = DefaultTextStyle.merge(
        style: fonte?.estilo(tamanho: (base.fontSize ?? 17) / TemaBlocos.leituraDe(context).escala),
        textAlign: alinhar,
        child: w,
      );
    }
    if (t.traco == 'mao' || t.traco == 'limpo') w = TracoDoBloco(mao: t.traco == 'mao', child: w);

    final fundo = cores.ler(t.fundo);
    final sombra = t.sombra;
    if (fundo != null || sombra != null) {
      w = Moldura(
        fundo: fundo,
        raio: 14,
        padding: fundo != null ? const EdgeInsets.all(12) : null,
        sombraSuave: sombra == 'suave',
        sombraColada: sombra == 'colada',
        sombraDura: sombra == 'dura' ? cores.tinta : null,
        rascunho: t.traco == null ? null : t.traco == 'mao',
        semente: semente,
        child: w,
      );
    }
    if (t.giro != 0) w = Transform.rotate(angle: t.giro * math.pi / 180, child: w);
    if (t.opacidade != null) w = Opacity(opacity: t.opacidade!.clamp(0, 1).toDouble(), child: w);

    final alinhamento = switch (t.alinhar) {
      'centro' => Alignment.topCenter,
      'direita' => Alignment.topRight,
      _ => Alignment.topLeft,
    };
    if (t.largura != null) {
      final l = t.largura!;
      final filho = w;
      w = LayoutBuilder(
        builder: (context, c) {
          final total = c.maxWidth.isFinite ? c.maxWidth : MediaQuery.sizeOf(context).width;
          return Align(alignment: alinhamento, child: SizedBox(width: math.min(total, l.emPx(total)), child: filho));
        },
      );
    } else if (t.alinhar == 'centro' || t.alinhar == 'direita') {
      w = Align(alignment: alinhamento, child: w);
    }
    if (t.espaco != null) w = Padding(padding: EdgeInsets.symmetric(vertical: t.espaco!), child: w);
    return w;
  }
}
