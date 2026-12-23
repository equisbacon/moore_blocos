import 'package:flutter/widgets.dart';

import 'balao_layout.dart';

/// Balão de quadrinhos avulso (fora de um quadro): o texto define o tamanho,
/// a cauda sai de baixo e aponta para [alvo] (0 a 1, da esquerda para a
/// direita). [quem] escolhe a cor clara do balão (Fernanda, Matheus, Moore).
class BalaoHQ extends StatelessWidget {
  const BalaoHQ({super.key, required this.texto, this.tipo = 'fala', this.alvo = .5, this.quem = '', this.maxLargura = 216, this.semente = 1});

  final String texto, tipo, quem;
  final double alvo, maxLargura;
  final int semente;

  @override
  Widget build(BuildContext context) {
    final t = tipoDeBalao(tipo);
    final m = medirBalao(texto, maxLargura, tipo: t);
    final margem = t == 'grito' ? m.a * .3 + 6 : 8.0;
    final larg = 2 * m.a + 2 * margem, alt = 2 * m.bk + 8 + (t == 'narracao' ? 0 : 26);
    return Semantics(
      label: '${t == 'pensamento' ? 'pensa' : 'diz'}: ${textoDoBalao(texto)}',
      child: ExcludeSemantics(
        child: CustomPaint(
          size: Size(larg, alt),
          painter: _PintorDoBalaoAvulso(t, m, quem, alvo, semente),
        ),
      ),
    );
  }
}

class _PintorDoBalaoAvulso extends CustomPainter {
  _PintorDoBalaoAvulso(this.tipo, this.m, this.quem, this.alvo, this.semente);
  final String tipo, quem;
  final ({double a, double b, double bk, List<String> linhas}) m;
  final double alvo;
  final int semente;

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = m.bk + 4;
    pintarBalao(
      canvas,
      tipo: tipo == 'narracao' ? 'fala' : tipo,
      cx: cx,
      cy: cy,
      a: m.a,
      b: m.b,
      linhas: m.linhas,
      tintura: tipo == 'narracao' ? const Color(0xFFF1C24A) : tintaDoPersonagem(quem),
      ponta: Offset(cx + (alvo - .5) * m.a * 1.2, cy + m.b + 22),
      semente: semente,
    );
  }

  @override
  bool shouldRepaint(_PintorDoBalaoAvulso o) => o.tipo != tipo || o.quem != quem || o.alvo != alvo || o.m != m;
}
