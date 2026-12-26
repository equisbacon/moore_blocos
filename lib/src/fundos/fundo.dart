import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../tema/cores_blocos.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';

/// Fundo da página: pinta o padrão (rolando junto com o conteúdo) e troca
/// a paleta e a fonte quando o fundo pede (cor, papel, quadro, planta).
class FundoDaPagina extends StatelessWidget {
  const FundoDaPagina({super.key, this.fundo = 'padrao', this.cor, required this.child});

  /// padrao, cor, pontilhado, quadriculado, pautado, papel, quadro, planta.
  final String fundo;

  /// Cor do fundo `cor` (css).
  final String? cor;
  final Widget child;

  /// Paleta da página para [fundo] sobre a paleta [base] do tema.
  static CoresBlocos paleta(CoresBlocos base, String fundo, Color? cor) => switch (fundo) {
        'cor' when cor != null => base.sobreCor(cor),
        'papel' => CoresBlocos.claro.copiar(
            fundo: const Color(0xFFF3E7C9),
            tinta: const Color(0xFF3B2A14),
            suave: const Color(0xFF6B5232),
            cartao: const Color(0xFFFBF3DE),
            linha: const Color(0xFFD9C69B),
            narracao: const Color(0xFFEADBB4),
            roxoTexto: const Color(0xFF7A3E1D),
          ),
        'quadro' => CoresBlocos.escuroPadrao.copiar(
            fundo: const Color(0xFF26352C),
            tinta: const Color(0xFFF4F4EC),
            suave: const Color(0xFFC9D2C4),
            cartao: const Color(0xFF2F4136),
            linha: const Color(0xFF4C6455),
            narracao: const Color(0xFF34483B),
          ),
        'planta' => CoresBlocos.escuroPadrao.copiar(
            fundo: const Color(0xFF1D4E89),
            tinta: const Color(0xFFF2F7FF),
            suave: const Color(0xFFBCD3F2),
            cartao: const Color(0xFF245A9B),
            linha: const Color(0xFF5B86C0),
            narracao: const Color(0xFF2A62A6),
            roxoTexto: const Color(0xFFFFE08A),
          ),
        _ => base,
      };

  /// Fonte de leitura que o fundo pede (papel serifado, quadro à mão).
  static FonteBloco? fonte(String fundo) => switch (fundo) {
        'papel' => FonteBloco.serifa,
        'quadro' => FonteBloco.mao,
        _ => null,
      };

  /// Entrelinha que alinha o texto à pauta.
  static const pauta = 32.0;

  @override
  Widget build(BuildContext context) {
    final base = TemaBlocos.coresDe(context);
    final c = paleta(base, fundo, base.ler(cor));
    final fonte = FundoDaPagina.fonte(fundo) ?? TemaBlocos.leituraDe(context);
    final tamanho = TemaBlocos.tamanhoDe(context);
    final estilo = fonte.estilo(tamanho: tamanho, cor: c.tinta, altura: fundo == 'pautado' ? pauta / (tamanho * fonte.escala) : null);
    return TemaBlocos.trocar(
      context,
      cores: c,
      leitura: fonte,
      child: CustomPaint(
        painter: _PintaFundo(fundo, c),
        child: DefaultTextStyle(style: estilo, child: child),
      ),
    );
  }
}

class _PintaFundo extends CustomPainter {
  _PintaFundo(this.fundo, this.c);
  final String fundo;
  final CoresBlocos c;

  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(r, Paint()..color = c.fundo);
    switch (fundo) {
      case 'pontilhado':
        final p = Paint()..color = (c.escuro ? const Color(0xFF55525C) : const Color(0xFFD9D3E6));
        for (var y = 9.0; y < size.height; y += 18) {
          for (var x = 9.0; x < size.width; x += 18) {
            canvas.drawCircle(Offset(x, y), 1.1, p);
          }
        }
      case 'quadriculado':
        _grade(canvas, size, 24, Paint()
          ..color = (c.escuro ? const Color(0xFF3A3840) : const Color(0xFFE9E4F3))
          ..strokeWidth = 1);
      case 'pautado':
        final p = Paint()
          ..color = (c.escuro ? const Color(0xFF3F4A5C) : const Color(0x599CC3E8))
          ..strokeWidth = 1;
        // A primeira linha cai sob a primeira linha de texto (padding 20 + pauta).
        for (var y = 20.0 + FundoDaPagina.pauta - 6; y < size.height; y += FundoDaPagina.pauta) {
          canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
        }
        canvas.drawLine(const Offset(14, 0), Offset(14, size.height), Paint()
          ..color = const Color(0x66F08A8A)
          ..strokeWidth = 1.5);
      case 'papel':
        canvas.drawRect(
          r,
          Paint()
            ..shader = RadialGradient(
              colors: const [Color(0x00000000), Color(0x00000000), Color(0x2E7A5520)],
              stops: const [0, .6, 1],
              radius: .9,
            ).createShader(Rect.fromCenter(center: r.center, width: size.width, height: math.max(size.height, size.width))),
        );
        // Fibras do papel: pontinhos fixos, sempre os mesmos.
        final f = Paint()..color = const Color(0x147A5520);
        var s = 17;
        for (var i = 0; i < size.width * size.height / 900; i++) {
          s = (s * 1103515245 + 12345) & 0x7fffffff;
          final x = (s % 10000) / 10000 * size.width;
          s = (s * 1103515245 + 12345) & 0x7fffffff;
          final y = (s % 10000) / 10000 * size.height;
          canvas.drawCircle(Offset(x, y), .9, f);
        }
      case 'quadro':
        // Pó de giz: manchas claras bem leves.
        final g = Paint()
          ..color = const Color(0x0DFFFFFF)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 30);
        for (var y = 80.0; y < size.height; y += 260) {
          canvas.drawCircle(Offset(size.width * (.25 + .5 * ((y ~/ 260) % 2)), y), 90, g);
        }
      case 'planta':
        _grade(canvas, size, 20, Paint()
          ..color = const Color(0x1FFFFFFF)
          ..strokeWidth = 1);
        _grade(canvas, size, 100, Paint()
          ..color = const Color(0x38FFFFFF)
          ..strokeWidth = 1.2);
    }
  }

  void _grade(Canvas canvas, Size size, double passo, Paint p) {
    for (var x = .5; x < size.width; x += passo) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), p);
    }
    for (var y = .5; y < size.height; y += passo) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_PintaFundo o) => o.fundo != fundo || o.c != c;
}
