import 'package:flutter/widgets.dart';

import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';
import 'moldura.dart';

/// Botão dos blocos de atividade: caixa em traço de mão com o texto no meio.
/// [principal] pinta de roxo; sem [aoTocar] fica apagado.
class BotaoDeBloco extends StatelessWidget {
  const BotaoDeBloco(this.texto, {super.key, this.aoTocar, this.principal = true, this.semente = 1, this.pequeno = false});

  final String texto;
  final VoidCallback? aoTocar;
  final bool principal, pequeno;
  final int semente;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final ativo = aoTocar != null;
    return Semantics(
      button: true,
      enabled: ativo,
      label: texto,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: aoTocar,
        behavior: HitTestBehavior.opaque,
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: pequeno ? 32 : 44, minWidth: pequeno ? 0 : 96),
          child: Moldura(
            fundo: !ativo ? c.linha : (principal ? c.roxo : c.cartao),
            borda: !ativo ? c.linha : c.roxo,
            raio: pequeno ? 10 : 22,
            semente: semente,
            padding: EdgeInsets.symmetric(horizontal: pequeno ? 12 : 20, vertical: pequeno ? 4 : 10),
            child: Center(
              widthFactor: 1,
              child: Text(
                texto,
                style: FonteBloco.titulo.estilo(tamanho: corpo * (pequeno ? .8 : .95), cor: !ativo ? c.suave : (principal ? const Color(0xFFFFFFFF) : c.roxoTexto), peso: FontWeight.w700),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
