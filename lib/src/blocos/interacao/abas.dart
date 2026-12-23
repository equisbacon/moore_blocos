import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/moldura.dart';
import '../../comum/rascunho.dart';
import '../../licao/ambiente.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/bloco_view.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import 'acordeao.dart';

class DefAbas extends DefinicaoDeBloco {
  const DefAbas();
  @override
  String get tipo => 'abas';
  @override
  String get nome => 'Abas';
  @override
  String get grupo => 'Interação simples';
  @override
  String get descricao =>
      'Mesmo assunto em versões lado a lado: níveis, jeitos de resolver, antes e depois.';
  @override
  List<ParametroDeBloco> get parametros => const [
    ParametroDeBloco(
      'abas',
      TipoDeCampo.lista,
      obrigatorio: true,
      nota: '{titulo, blocos}[]',
    ),
  ];

  @override
  Iterable<Bloco> filhos(Bloco b) => blocosDosItens(b, 'abas');

  @override
  Widget construir(BuildContext context, Bloco b) => Abas(
    titulos: [
      for (final i in lerLista(b['abas'])) lerTexto(lerMapa(i)['titulo']) ?? '',
    ],
    conteudos: [for (final i in lerLista(b['abas'])) blocosDoItem(i)],
    semente: sementeDe(b.id),
  );
}

class Abas extends StatefulWidget {
  const Abas({
    super.key,
    required this.titulos,
    required this.conteudos,
    this.semente = 1,
  });
  final List<String> titulos;
  final List<List<Bloco>> conteudos;
  final int semente;

  @override
  State<Abas> createState() => _AbasState();
}

class _AbasState extends State<Abas> {
  int _atual = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.titulos.isEmpty) return const SizedBox.shrink();
    final cores = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final atual = _atual.clamp(0, widget.titulos.length - 1);
    // Abas como orelhas de pasta: a ativa se funde com o cartão do conteúdo.
    final orelhas = SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < widget.titulos.length; i++)
            Padding(
              padding: EdgeInsets.only(
                right: i == widget.titulos.length - 1 ? 0 : 4,
              ),
              child: Semantics(
                button: true,
                selected: i == atual,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    if (i == atual) return;
                    AmbienteDaLicao.tocar(context, Efeito.alternar);
                    setState(() => _atual = i);
                  },
                  child: CustomPaint(
                    painter: _PintorDaOrelha(
                      ativa: i == atual,
                      cor: cores.roxo,
                      linha: cores.linha,
                      papel: cores.cartao,
                      inativa: cores.roxo.withValues(alpha: .07),
                      semente: widget.semente + i,
                    ),
                    child: AnimatedPadding(
                      duration: const Duration(milliseconds: 160),
                      padding: EdgeInsets.fromLTRB(
                        12,
                        i == atual ? 11 : 8,
                        12,
                        i == atual ? 10 : 7,
                      ),
                      child: Text(
                        widget.titulos[i],
                        maxLines: 1,
                        softWrap: false,
                        textAlign: TextAlign.center,
                        style: FonteBloco.titulo.estilo(
                          tamanho: corpo * .88,
                          cor: i == atual ? cores.roxoTexto : cores.suave,
                          peso: FontWeight.w700,
                          altura: 1.15,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        orelhas,
        Transform.translate(
          offset: const Offset(0, -2),
          child: Moldura(
            fundo: cores.cartao,
            borda: cores.roxo.withValues(alpha: .6),
            raio: 14,
            semente: widget.semente + 40,
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
            child: AnimatedSize(
              duration: const Duration(milliseconds: 180),
              alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 160),
                child: KeyedSubtree(
                  key: ValueKey('aba$atual'),
                  child: ListaDeBlocos(widget.conteudos[atual]),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PintorDaOrelha extends CustomPainter {
  _PintorDaOrelha({
    required this.ativa,
    required this.cor,
    required this.linha,
    required this.papel,
    required this.inativa,
    required this.semente,
  });
  final bool ativa;
  final Color cor, linha, papel, inativa;
  final int semente;

  @override
  void paint(Canvas canvas, Size s) {
    const r = 12.0;
    final topo = Path()
      ..moveTo(0, s.height)
      ..lineTo(0, r)
      ..quadraticBezierTo(0, 0, r, 0)
      ..lineTo(s.width - r, 0)
      ..quadraticBezierTo(s.width, 0, s.width, r)
      ..lineTo(s.width, s.height);
    final fecha = Path.from(topo)..close();
    canvas.drawPath(
      tremer(fecha, amp: .6, semente: semente, passo: 4),
      Paint()..color = ativa ? papel : inativa,
    );
    canvas.drawPath(
      tremer(topo, amp: .7, semente: semente + 2, passo: 4),
      Paint()
        ..color = ativa ? cor.withValues(alpha: .6) : linha
        ..style = PaintingStyle.stroke
        ..strokeWidth = ativa ? 2 : 1.6
        ..strokeJoin = StrokeJoin.round,
    );
    if (ativa) {
      // Cobre a linha do cartão sob a orelha ativa, para as duas peças virarem uma.
      canvas.drawRect(
        Rect.fromLTWH(2, s.height - 2, s.width - 4, 5),
        Paint()..color = papel,
      );
      canvas.drawPath(
        tremerPontos(
          [Offset(12, 3.5), Offset(s.width - 12, 3.5)],
          fechado: false,
          amp: .6,
          semente: semente,
        ),
        Paint()
          ..color = cor
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_PintorDaOrelha o) =>
      o.ativa != ativa ||
      o.cor != cor ||
      o.linha != linha ||
      o.papel != papel ||
      o.semente != semente;
}
