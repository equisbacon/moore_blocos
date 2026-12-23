import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/moldura.dart';
import '../../comum/rascunho.dart';
import '../../licao/ambiente.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/cores_blocos.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/formula_bloco.dart';
import '../../texto/texto_rico.dart';

const estilosDeFormula = ['toque', 'setas', 'chamadas'];

class ParteDeFormula {
  const ParteDeFormula({required this.tex, this.rotulo, this.cor, this.explica});
  final String tex;
  final String? rotulo, explica;
  final String? cor;

  bool get anotada => rotulo != null && rotulo!.isNotEmpty;

  factory ParteDeFormula.deJson(Map<String, Object?> m) => ParteDeFormula(
        tex: lerTexto(m['tex']) ?? '',
        rotulo: lerTexto(m['rotulo']),
        cor: lerTexto(m['cor']),
        explica: lerTexto(m['explica']),
      );
}

class DefFormula extends DefinicaoDeBloco {
  const DefFormula();
  @override
  String get tipo => 'formula';
  @override
  String get nome => 'Fórmula anotada';
  @override
  String get grupo => 'Matemática';
  @override
  String get descricao => 'Cada pedaço da fórmula tem cor, rótulo e explicação ao tocar.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('partes', TipoDeCampo.lista, obrigatorio: true, nota: '{tex, rotulo?, cor?, explica?}[]; partes sem rótulo são só texto (=, +)'),
        ParametroDeBloco('estilo', TipoDeCampo.opcao, padrao: 'toque', opcoes: estilosDeFormula, nota: 'toque: clica na parte. setas: seta curva em cada parte, com nome. chamadas: nome numa etiqueta com seta'),
        ParametroDeBloco('papel', TipoDeCampo.opcao, opcoes: ['caderno'], nota: 'fundo de caderno e fonte de mão'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => FormulaAnotada(
        partes: [for (final p in lerLista(b['partes'])) ParteDeFormula.deJson(lerMapa(p))],
        estilo: lerTexto(b['estilo']) ?? 'toque',
        caderno: lerTexto(b['papel']) == 'caderno',
        semente: sementeDe(b.id),
      );
}

class FormulaAnotada extends StatefulWidget {
  const FormulaAnotada({super.key, required this.partes, this.estilo = 'toque', this.caderno = false, this.semente = 1});
  final List<ParteDeFormula> partes;
  final String estilo;
  final bool caderno;
  final int semente;

  @override
  State<FormulaAnotada> createState() => _FormulaAnotadaState();
}

class _FormulaAnotadaState extends State<FormulaAnotada> {
  int? _sel;

  Color _cor(ParteDeFormula p, CoresBlocos c) => c.ler(p.cor) ?? c.roxo;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final st = widget.estilo == 'setas' || widget.estilo == 'chamadas' ? widget.estilo : 'toque';
    final cad = widget.caderno;
    final tinta = cad ? const Color(0xFF203040) : c.tinta;
    final fonteRotulo = cad ? FonteBloco.caneta : FonteBloco.titulo;
    final tam = corpo * 2.0;
    final altTex = tam * 1.9;

    Widget parte(int i) {
      final p = widget.partes[i];
      final cor = p.anotada ? _cor(p, c) : tinta;
      final marcada = _sel == i;
      final texto = FormulaTex(p.tex, tamanho: tam, cor: cor, mao: cad);
      // No estilo toque a parte ganha fundo suave e sublinhado à mão; nos outros
      // ela fica limpa e o rótulo faz o papel de anotação.
      final tex = SizedBox(
        height: altTex,
        child: Align(
          widthFactor: 1,
          child: st == 'toque' && p.anotada
              ? CustomPaint(
                  painter: _PintorDoSublinhado(cor, marcada: marcada, semente: widget.semente + i),
                  child: Padding(padding: const EdgeInsets.fromLTRB(7, 2, 7, 6), child: texto),
                )
              : Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: texto),
        ),
      );
      Widget rotulo(double maxW) => ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxW),
            child: Text(p.rotulo!, textAlign: TextAlign.center, style: fonteRotulo.estilo(tamanho: corpo * (cad ? .82 : .72), cor: cor, peso: FontWeight.w700, altura: 1.15)),
          );
      Widget col;
      switch (st) {
        case 'setas':
          // A seta nasce embaixo do rótulo e sobe curvando até a parte.
          col = Column(mainAxisSize: MainAxisSize.min, children: [
            CustomPaint(
              painter: p.anotada ? _PintorDeSeta(cor, curva: true, semente: widget.semente + i, altTex: altTex) : null,
              child: Column(mainAxisSize: MainAxisSize.min, children: [tex, SizedBox(height: p.anotada ? 30 : 0)]),
            ),
            if (p.anotada) Padding(padding: const EdgeInsets.only(top: 2), child: rotulo(84)),
          ]);
        case 'chamadas':
          col = Column(mainAxisSize: MainAxisSize.min, children: [
            if (p.anotada)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(color: cor.withValues(alpha: .12), borderRadius: BorderRadius.circular(9), border: Border.all(color: cor, width: 1.6)),
                child: rotulo(92),
              ),
            CustomPaint(
              painter: p.anotada ? _PintorDeSeta(cor, curva: false, semente: widget.semente + i, altTex: altTex) : null,
              child: Column(mainAxisSize: MainAxisSize.min, children: [SizedBox(height: p.anotada ? 20 : 0), tex]),
            ),
          ]);
        default:
          col = tex;
      }
      if (!p.anotada) return col;
      return Semantics(
        button: true,
        label: '${p.rotulo}${p.explica == null ? '' : '. ${p.explica}'}',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () {
            AmbienteDaLicao.tocar(context, Efeito.dica);
            setState(() => _sel = _sel == i ? null : i);
          },
          child: col,
        ),
      );
    }

    final sel = _sel == null ? null : widget.partes[_sel!];
    final selCor = sel == null ? null : _cor(sel, c);
    final dicaFinal = sel == null && widget.partes.any((p) => p.explica != null && p.explica!.isNotEmpty);

    Widget miolo = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: st == 'chamadas' ? WrapCrossAlignment.end : WrapCrossAlignment.start,
        spacing: st == 'toque' ? 2 : 6,
        runSpacing: 10,
        children: [for (var i = 0; i < widget.partes.length; i++) parte(i)],
      ),
      AnimatedSize(
        duration: const Duration(milliseconds: 180),
        alignment: Alignment.topCenter,
        child: sel != null && sel.explica != null && sel.explica!.isNotEmpty
            ? Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
                  decoration: BoxDecoration(color: selCor!.withValues(alpha: .1), borderRadius: BorderRadius.circular(12), border: Border(left: BorderSide(color: selCor, width: 4))),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    Text(sel.rotulo ?? '', style: fonteRotulo.estilo(tamanho: corpo * .85, cor: selCor, peso: FontWeight.w700)),
                    const SizedBox(height: 2),
                    TextoRico(sel.explica, estilo: (cad ? FonteBloco.caneta : FonteBloco.leitura).estilo(tamanho: corpo * .92, cor: tinta)),
                  ]),
                ),
              )
            : const SizedBox(width: double.infinity),
      ),
      if (dicaFinal)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Text('toque numa parte colorida', textAlign: TextAlign.center, style: FonteBloco.mao.estilo(tamanho: corpo * .75, cor: cad ? const Color(0xFF6A7A8A) : c.suave)),
        ),
    ]);
    if (cad) {
      miolo = DecoratedBox(
        decoration: BoxDecoration(color: const Color(0xFFFDFCF4), borderRadius: BorderRadius.circular(6), border: Border.all(color: const Color(0xFF9CC3E8), width: 1.5)),
        child: Stack(children: [
          Positioned.fill(child: CustomPaint(painter: _Pauta())),
          Padding(padding: const EdgeInsets.all(14), child: miolo),
        ]),
      );
    } else {
      miolo = Moldura(
        fundo: c.cartao,
        borda: c.linha,
        raio: 16,
        semente: widget.semente,
        padding: const EdgeInsets.fromLTRB(12, 14, 12, 12),
        child: miolo,
      );
    }
    return miolo;
  }
}

class _Pauta extends CustomPainter {
  @override
  void paint(Canvas c, Size s) {
    final p = Paint()
      ..color = const Color(0x4D6EA0D2)
      ..strokeWidth = 1;
    for (var y = 19.0; y < s.height; y += 20) {
      c.drawLine(Offset(0, y), Offset(s.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_Pauta o) => false;
}

/// Sublinhado à mão com fundo suave sob a parte colorida (estilo toque).
class _PintorDoSublinhado extends CustomPainter {
  _PintorDoSublinhado(this.cor, {required this.marcada, required this.semente});
  final Color cor;
  final bool marcada;
  final int semente;

  @override
  void paint(Canvas canvas, Size s) {
    final caixa = RRect.fromRectAndRadius(Offset.zero & s, const Radius.circular(10));
    canvas.drawRRect(caixa, Paint()..color = cor.withValues(alpha: marcada ? .18 : .08));
    final y = s.height - 3.5;
    final linha = tremerPontos([Offset(5, y), Offset(s.width - 5, y)], fechado: false, amp: 1.1, semente: semente, passo: 6);
    canvas.drawPath(linha, Paint()..color = cor..style = PaintingStyle.stroke..strokeWidth = marcada ? 3.2 : 2.4..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_PintorDoSublinhado o) => o.cor != cor || o.marcada != marcada || o.semente != semente;
}

/// Seta de anotação. Curva (setas): sai de baixo do rótulo e sobe até a parte,
/// numa curva em "S" à mão. Reta (chamadas): desce do rótulo até a parte.
/// O painter cobre só a parte e o vão da seta, e a seta fica no centro.
class _PintorDeSeta extends CustomPainter {
  _PintorDeSeta(this.cor, {required this.curva, required this.semente, required this.altTex});
  final Color cor;
  final bool curva;
  final int semente;
  final double altTex;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final cx = s.width / 2;
    if (curva) {
      final lado = semente.isEven ? 1.0 : -1.0;
      final topo = Offset(cx, altTex - 4), base = Offset(cx + 14 * lado, s.height - 1);
      final caminho = Path()
        ..moveTo(base.dx, base.dy)
        ..cubicTo(base.dx + 12 * lado, base.dy - 8, cx - 12 * lado, topo.dy + 18, topo.dx, topo.dy + 3);
      canvas.drawPath(tremer(caminho, amp: .6, semente: semente, passo: 4), p);
      // Ponta: dois traços curtos que acompanham a chegada da curva.
      canvas.drawPath(Path()..moveTo(topo.dx - 6.5, topo.dy + 10)..lineTo(topo.dx, topo.dy + 2)..lineTo(topo.dx + 6.5, topo.dy + 9), p);
    } else {
      final topo = Offset(cx, 1), base = Offset(cx, s.height - altTex - 3);
      canvas.drawPath(tremerPontos([topo, base], fechado: false, amp: .8, semente: semente, passo: 5), p);
      canvas.drawPath(Path()..moveTo(base.dx - 6, base.dy - 7)..lineTo(base.dx, base.dy)..lineTo(base.dx + 6, base.dy - 7), p);
    }
  }

  @override
  bool shouldRepaint(_PintorDeSeta o) => o.cor != cor || o.curva != curva || o.semente != semente || o.altTex != altTex;
}
