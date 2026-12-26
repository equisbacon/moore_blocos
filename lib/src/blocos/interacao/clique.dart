import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/moldura.dart';
import '../../licao/ambiente.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/bloco_view.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class DefClique extends DefinicaoDeBloco {
  const DefClique();
  @override
  String get tipo => 'clique';
  @override
  String get nome => 'Botão com balão';
  @override
  String get grupo => 'Interação simples';
  @override
  String get descricao => 'Botão que abre um balão com texto ou blocos. Para "por quê?", curiosidade, definição rápida.';
  @override
  List<String> get camposDeBlocos => const ['blocos'];
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('botao', TipoDeCampo.texto, obrigatorio: true),
        ParametroDeBloco('blocos', TipoDeCampo.blocos, obrigatorio: true, nota: 'conteúdo do balão'),
        ParametroDeBloco('depois', TipoDeCampo.texto, nota: 'texto que segue o botão na linha'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => BotaoComBalao(
        botao: lerTexto(b['botao']) ?? '',
        depois: lerTexto(b['depois']),
        conteudo: b.filhos('blocos'),
        semente: sementeDe(b.id),
      );
}

class BotaoComBalao extends StatefulWidget {
  const BotaoComBalao({super.key, required this.botao, this.depois, required this.conteudo, this.semente = 1});
  final String botao;
  final String? depois;
  final List<Bloco> conteudo;
  final int semente;

  @override
  State<BotaoComBalao> createState() => _BotaoComBalaoState();
}

class _BotaoComBalaoState extends State<BotaoComBalao> {
  bool _aberto = false;

  @override
  Widget build(BuildContext context) {
    final cores = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: 10, runSpacing: 6, children: [
        Semantics(
          button: true,
          expanded: _aberto,
          child: GestureDetector(
            onTap: () {
              AmbienteDaLicao.tocar(context, Efeito.alternar);
              setState(() => _aberto = !_aberto);
            },
            child: Moldura(
              fundo: _aberto ? cores.roxo : cores.roxo.withValues(alpha: .14),
              borda: cores.roxo,
              raio: 20,
              semente: widget.semente,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Text(widget.botao, style: FonteBloco.titulo.estilo(tamanho: corpo * .95, cor: _aberto ? const Color(0xFFFFFFFF) : cores.roxoTexto, peso: FontWeight.w700)),
            ),
          ),
        ),
        if (widget.depois != null && widget.depois!.isNotEmpty) TextoRico(widget.depois!),
      ]),
      AnimatedSize(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        alignment: Alignment.topLeft,
        child: _aberto
            ? Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Moldura(
                  fundo: cores.cartao,
                  borda: cores.roxo,
                  raio: 14,
                  semente: widget.semente + 2,
                  padding: const EdgeInsets.all(14),
                  child: ListaDeBlocos(widget.conteudo),
                ),
              )
            : const SizedBox(width: double.infinity),
      ),
    ]);
  }
}
