import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/moldura.dart';
import '../../licao/ambiente.dart';
import '../../licao/estado.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class DefChecklist extends DefinicaoDeBloco {
  const DefChecklist();
  @override
  String get tipo => 'checklist';
  @override
  String get nome => 'Lista com checkbox';
  @override
  String get grupo => 'Texto e estrutura';
  @override
  String get descricao => 'O aluno marca os itens. Bom para experimento em casa e revisão. O estado fica salvo.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('itens', TipoDeCampo.lista, obrigatorio: true, nota: 'texto rico[]'),
        ParametroDeBloco('aoCompletar', TipoDeCampo.textoRico, nota: 'mensagem quando marcar tudo'),
        ParametroDeBloco('salvar', TipoDeCampo.bool, padrao: true, nota: 'guarda no progresso do aluno'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => Checklist(
        id: b.id,
        itens: [for (final i in lerLista(b['itens'])) lerTexto(i) ?? ''],
        aoCompletar: lerTexto(b['aoCompletar']),
        salvar: lerBool(b['salvar'], true),
      );
}

class Checklist extends StatefulWidget {
  const Checklist({super.key, required this.id, required this.itens, this.aoCompletar, this.salvar = true});
  final String id;
  final List<String> itens;
  final String? aoCompletar;
  final bool salvar;

  @override
  State<Checklist> createState() => _ChecklistState();
}

class _ChecklistState extends State<Checklist> {
  Set<int> _marcados = {};
  bool _lido = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lido) return;
    _lido = true;
    final s = AmbienteDaLicao.maybeDe(context)?.estado.salvo(widget.id);
    if (widget.salvar && s != null) _marcados = {for (final i in lerLista(s['marcados'])) ?lerInteiro(i)};
  }

  void _alternar(int i) {
    final a = AmbienteDaLicao.maybeDe(context);
    setState(() => _marcados.contains(i) ? _marcados.remove(i) : _marcados.add(i));
    final completo = _marcados.length == widget.itens.length;
    a?.sons?.tocar(completo ? Efeito.concluir : Efeito.alternar);
    if (widget.salvar) a?.estado.salvar(widget.id, {'marcados': _marcados.toList()..sort()});
    a?.estado.emitir(EventoDaLicao(widget.id, completo ? 'completou' : 'marcou', valores: {'item': i, 'marcados': _marcados.length}));
  }

  @override
  Widget build(BuildContext context) {
    final cores = TemaBlocos.coresDe(context);
    final base = DefaultTextStyle.of(context).style;
    final completo = widget.itens.isNotEmpty && _marcados.length == widget.itens.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widget.itens.length; i++) ...[
          Semantics(
            checked: _marcados.contains(i),
            button: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => _alternar(i),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Padding(padding: const EdgeInsets.only(top: 2, right: 10), child: _Caixinha(marcada: _marcados.contains(i))),
                    Expanded(
                      child: AnimatedDefaultTextStyle(
                        duration: const Duration(milliseconds: 160),
                        style: _marcados.contains(i)
                            ? base.copyWith(color: cores.suave, decoration: TextDecoration.lineThrough, decorationColor: cores.suave)
                            : base,
                        child: TextoRico(widget.itens[i]),
                      ),
                    ),
                  ]),
                ),
              ),
            ),
          ),
          LinhaTracejada(cor: cores.linha),
        ],
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: completo && widget.aoCompletar != null
              ? TextoRico(widget.aoCompletar, estilo: TextStyle(fontWeight: FontWeight.w700, color: cores.verdeTexto))
              : Text('${_marcados.length} de ${widget.itens.length}', style: base.copyWith(fontSize: (base.fontSize ?? 17) * 14 / 17, color: cores.suave)),
        ),
      ],
    );
  }
}

/// Caixinha de marcar: controle, então sempre limpa (sem traço de mão).
class _Caixinha extends StatelessWidget {
  const _Caixinha({required this.marcada});
  final bool marcada;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 140),
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        color: marcada ? c.roxo : c.cartao,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: marcada ? c.roxo : c.suave, width: 2),
      ),
      child: marcada ? const CustomPaint(painter: _Visto()) : null,
    );
  }
}

class _Visto extends CustomPainter {
  const _Visto();
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(size.width * .22, size.height * .52)
        ..lineTo(size.width * .43, size.height * .72)
        ..lineTo(size.width * .78, size.height * .3),
      p,
    );
  }

  @override
  bool shouldRepaint(_Visto o) => false;
}
