import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/icones.dart';
import '../../comum/moldura.dart';
import '../../comum/rascunho.dart';
import '../../licao/ambiente.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/bloco_view.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';

/// Blocos dentro de `itens[].blocos` ou `abas[].blocos`.
Iterable<Bloco> blocosDosItens(Bloco b, String campo) sync* {
  for (final i in lerLista(b.dados[campo])) {
    for (final x in lerLista(lerMapa(i)['blocos'])) {
      if (x is Map) yield Bloco.deJson(x);
    }
  }
}

List<Bloco> blocosDoItem(Object? item) => [
      for (final x in lerLista(lerMapa(item)['blocos']))
        if (x is Map) Bloco.deJson(x),
    ];

class DefAcordeao extends DefinicaoDeBloco {
  const DefAcordeao();
  @override
  String get tipo => 'acordeao';
  @override
  String get nome => 'Acordeão e spoiler';
  @override
  String get grupo => 'Interação simples';
  @override
  String get descricao => 'Seções que abrem e fecham. O estilo spoiler esconde resposta ou final de história.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('itens', TipoDeCampo.lista, obrigatorio: true, nota: '{titulo, blocos}[]'),
        ParametroDeBloco('estilo', TipoDeCampo.opcao, padrao: 'padrao', opcoes: ['padrao', 'spoiler']),
      ];

  @override
  Iterable<Bloco> filhos(Bloco b) => blocosDosItens(b, 'itens');

  @override
  Widget construir(BuildContext context, Bloco b) => Acordeao(
        titulos: [for (final i in lerLista(b['itens'])) lerTexto(lerMapa(i)['titulo']) ?? ''],
        conteudos: [for (final i in lerLista(b['itens'])) blocosDoItem(i)],
        spoiler: lerTexto(b['estilo']) == 'spoiler',
        semente: sementeDe(b.id),
      );
}

class Acordeao extends StatefulWidget {
  const Acordeao({super.key, required this.titulos, required this.conteudos, this.spoiler = false, this.semente = 1});
  final List<String> titulos;
  final List<List<Bloco>> conteudos;
  final bool spoiler;
  final int semente;

  @override
  State<Acordeao> createState() => _AcordeaoState();
}

class _AcordeaoState extends State<Acordeao> {
  final _abertos = <int>{};

  void _alternar(int i) {
    AmbienteDaLicao.tocar(context, widget.spoiler ? Efeito.pegar : Efeito.alternar);
    setState(() => _abertos.contains(i) ? _abertos.remove(i) : _abertos.add(i));
  }

  @override
  Widget build(BuildContext context) {
    final cores = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < widget.titulos.length; i++)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 10),
          child: _item(i, cores, corpo),
        ),
    ]);
  }

  Widget _item(int i, dynamic cores, double corpo) {
    final aberto = _abertos.contains(i);
    final spoiler = widget.spoiler;
    final cabecalho = Row(children: [
      if (spoiler)
        Padding(
          padding: const EdgeInsets.only(right: 10),
          child: Text('?', style: FonteBloco.hq.estilo(tamanho: corpo * 1.5, cor: cores.roxoTexto)),
        ),
      Expanded(child: Text(widget.titulos[i], style: FonteBloco.titulo.estilo(tamanho: corpo * 1.05, cor: cores.tinta, peso: FontWeight.w700))),
      if (!spoiler)
        AnimatedRotation(
          turns: aberto ? .5 : 0,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
          child: IconeDesenhado(TipoDeIcone.chevron, cor: cores.roxoTexto, tamanho: corpo * 1.25),
        ),
    ]);
    final conteudo = aberto
        ? Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (spoiler)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text('resposta', style: FonteBloco.mao.estilo(tamanho: corpo * .8, cor: cores.roxoTexto, peso: FontWeight.w700)),
                ),
              ListaDeBlocos(widget.conteudos[i]),
            ]),
          )
        : spoiler
            ? Padding(
                padding: const EdgeInsets.only(top: 10),
                child: CustomPaint(
                  painter: _PintorDoCobertor(cores.roxo, widget.semente + i),
                  child: SizedBox(
                    height: corpo * 3.2,
                    child: Center(
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: cores.cartao, borderRadius: BorderRadius.circular(20)),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Row(mainAxisSize: MainAxisSize.min, children: [
                              IconeDesenhado(TipoDeIcone.olho, cor: cores.roxoTexto, tamanho: corpo * 1.1),
                              const SizedBox(width: 8),
                              Text('toque para revelar', style: FonteBloco.mao.estilo(tamanho: corpo * .9, cor: cores.roxoTexto, peso: FontWeight.w700)),
                            ]),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              )
            : const SizedBox(width: double.infinity);
    return Moldura(
      fundo: aberto && !spoiler ? cores.roxo.withValues(alpha: .05) : cores.cartao,
      borda: aberto ? cores.roxo.withValues(alpha: .55) : cores.linha,
      raio: 14,
      semente: widget.semente + i,
      child: Semantics(
        button: true,
        expanded: aberto,
        label: spoiler && !aberto ? '${widget.titulos[i]}. Toque para revelar a resposta' : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _alternar(i),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              cabecalho,
              AnimatedSize(duration: const Duration(milliseconds: 220), curve: Curves.easeOut, alignment: Alignment.topCenter, child: conteudo),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Cobertura da resposta: hachura de lápis dentro de um contorno tracejado.
class _PintorDoCobertor extends CustomPainter {
  _PintorDoCobertor(this.cor, this.semente);
  final Color cor;
  final int semente;

  @override
  void paint(Canvas canvas, Size s) {
    final caixa = RRect.fromRectAndRadius((Offset.zero & s).deflate(1.5), const Radius.circular(10));
    canvas.save();
    canvas.clipRRect(caixa);
    canvas.drawRRect(caixa, Paint()..color = cor.withValues(alpha: .07));
    final lapis = Paint()
      ..color = cor.withValues(alpha: .26)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (var x = -s.height; x < s.width; x += 8) {
      final j = math.sin(x * .7 + semente) * 1.2;
      canvas.drawLine(Offset(x, s.height + j), Offset(x + s.height, j), lapis);
    }
    canvas.restore();
    final borda = tracejar(tremer(Path()..addRRect(caixa), amp: .8, semente: semente), traco: 7, vao: 5);
    canvas.drawPath(borda, Paint()..color = cor.withValues(alpha: .8)..style = PaintingStyle.stroke..strokeWidth = 1.8..strokeCap = StrokeCap.round);
  }

  @override
  bool shouldRepaint(_PintorDoCobertor o) => o.cor != cor || o.semente != semente;
}
