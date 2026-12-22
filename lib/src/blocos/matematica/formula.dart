import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/moldura.dart';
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
      final tex = SizedBox(
        height: altTex,
        child: Align(
          widthFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: marcada ? cor.withValues(alpha: .16) : (p.anotada && st == 'toque' ? cor.withValues(alpha: .07) : null),
              borderRadius: BorderRadius.circular(10),
              border: p.anotada && st == 'toque' ? Border(bottom: BorderSide(color: cor, width: marcada ? 3 : 2)) : null,
            ),
            child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2), child: FormulaTex(p.tex, tamanho: tam, cor: p.anotada ? cor : tinta, mao: cad)),
          ),
        ),
      );
      final rot = p.anotada
          ? Text(p.rotulo!, textAlign: TextAlign.center, style: fonteRotulo.estilo(tamanho: corpo * (cad ? .8 : .72), cor: cor, peso: FontWeight.w700))
          : null;
      Widget col;
      switch (st) {
        case 'setas':
          col = Column(mainAxisSize: MainAxisSize.min, children: [
            tex,
            SizedBox(height: 34, width: 56, child: p.anotada ? CustomPaint(painter: _PintorDeSeta(cor, curva: true, semente: widget.semente + i)) : null),
            if (rot != null) rot else SizedBox(height: corpo),
          ]);
        case 'chamadas':
          col = Column(mainAxisSize: MainAxisSize.min, children: [
            if (rot != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: cor.withValues(alpha: .12), borderRadius: BorderRadius.circular(8), border: Border.all(color: cor, width: 1.6)),
                child: rot,
              )
            else
              SizedBox(height: corpo * 1.5),
            SizedBox(height: 18, width: 20, child: p.anotada ? CustomPaint(painter: _PintorDeSeta(cor, curva: false, semente: widget.semente + i)) : null),
            tex,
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
        crossAxisAlignment: WrapCrossAlignment.start,
        spacing: 4,
        runSpacing: 6,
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

/// Seta do rótulo até a parte: curva (setas) ou reta (chamadas).
class _PintorDeSeta extends CustomPainter {
  _PintorDeSeta(this.cor, {required this.curva, required this.semente});
  final Color cor;
  final bool curva;
  final int semente;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final topo = Offset(s.width / 2, 2);
    if (curva) {
      final lado = semente.isEven ? 1.0 : -1.0;
      final ini = Offset(s.width / 2 + 8 * lado, s.height - 1);
      final path = Path()
        ..moveTo(ini.dx, ini.dy)
        ..quadraticBezierTo(s.width / 2 + 22 * lado, s.height * .45, topo.dx, topo.dy + 2);
      canvas.drawPath(path, p);
      canvas.drawPath(Path()..moveTo(topo.dx - 6, topo.dy + 9)..lineTo(topo.dx, topo.dy + 1)..lineTo(topo.dx + 6, topo.dy + 9), p);
    } else {
      final x = s.width / 2;
      canvas.drawLine(Offset(x, 0), Offset(x, s.height - 2), p);
      canvas.drawPath(Path()..moveTo(x - 5, s.height - 8)..lineTo(x, s.height - 1)..lineTo(x + 5, s.height - 8), p);
    }
  }

  @override
  bool shouldRepaint(_PintorDeSeta o) => o.cor != cor || o.curva != curva;
}
