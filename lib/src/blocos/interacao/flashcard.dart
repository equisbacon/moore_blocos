import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/moldura.dart';
import '../../licao/ambiente.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/analisador.dart';
import '../../texto/texto_rico.dart';

class DefFlashcard extends DefinicaoDeBloco {
  const DefFlashcard();
  @override
  String get tipo => 'flashcard';
  @override
  String get nome => 'Flashcard';
  @override
  String get grupo => 'Interação simples';
  @override
  String get descricao => 'Frente e verso. Toque para virar.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('frente', TipoDeCampo.textoRico, obrigatorio: true),
        ParametroDeBloco('verso', TipoDeCampo.textoRico, obrigatorio: true),
        ParametroDeBloco('cor', TipoDeCampo.cor, padrao: 'roxo', nota: 'cor da frente'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) {
    final cores = TemaBlocos.coresDe(context);
    return Flashcard(
      frente: lerTexto(b['frente']) ?? '',
      verso: lerTexto(b['verso']) ?? '',
      cor: cores.ler(lerTexto(b['cor'])) ?? cores.roxo,
      semente: sementeDe(b.id),
    );
  }
}

class Flashcard extends StatefulWidget {
  const Flashcard({super.key, required this.frente, required this.verso, required this.cor, this.semente = 1});
  final String frente, verso;
  final Color cor;
  final int semente;

  @override
  State<Flashcard> createState() => _FlashcardState();
}

class _FlashcardState extends State<Flashcard> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  bool _virado = false;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _virar() {
    AmbienteDaLicao.tocar(context, Efeito.alternar);
    _virado = !_virado;
    // Com "reduzir movimento" a carta troca sem girar.
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _c.value = _virado ? 1 : 0;
    } else {
      _virado ? _c.forward() : _c.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cores = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final claro = widget.cor.computeLuminance() > .55;
    final textoFrente = claro ? const Color(0xFF1B1B22) : const Color(0xFFFFFFFF);
    Widget face(String texto, Color fundo, Color tinta, Color borda, String dica, int s) => SizedBox(
          width: double.infinity,
          height: 150,
          child: Moldura(
            fundo: fundo,
            borda: borda,
            raio: 18,
            semente: s,
            sombraDura: cores.tinta.withValues(alpha: .18),
            padding: const EdgeInsets.all(18),
            child: Stack(children: [
              Center(
                child: TextoRico(texto, alinhar: TextAlign.center, estilo: FonteBloco.titulo.estilo(tamanho: corpo * 1.25, cor: tinta, peso: FontWeight.w700)),
              ),
              Align(alignment: Alignment.bottomRight, child: Text(dica, style: FonteBloco.mao.estilo(tamanho: corpo * .75, cor: tinta.withValues(alpha: .6)))),
            ]),
          ),
        );
    return Semantics(
      button: true,
      label: _virado ? 'Verso: ${textoPuro(analisarTexto(widget.verso))}' : 'Frente: ${textoPuro(analisarTexto(widget.frente))}. Toque para virar.',
      child: GestureDetector(
        onTap: _virar,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final a = Curves.easeInOut.transform(_c.value) * math.pi;
            final mostraVerso = a > math.pi / 2;
            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, .0012)
                ..rotateY(a),
              child: mostraVerso
                  ? Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.rotationY(math.pi),
                      child: face(widget.verso, cores.cartao, cores.tinta, cores.linha, 'toque para voltar', widget.semente + 1),
                    )
                  : face(widget.frente, widget.cor, textoFrente, widget.cor, 'toque para virar', widget.semente),
            );
          },
        ),
      ),
    );
  }
}
