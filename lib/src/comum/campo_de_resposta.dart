import 'package:flutter/widgets.dart';

import '../tema/tema_blocos.dart';
import 'moldura.dart';

/// Campo de texto de uma linha (ou várias) no estilo dos blocos, só com
/// widgets básicos (o pacote não usa material).
class CampoDeResposta extends StatefulWidget {
  const CampoDeResposta({
    super.key,
    required this.controlador,
    this.dica,
    this.teclado = TextInputType.text,
    this.linhas = 1,
    this.largura,
    this.travado = false,
    this.cor,
    this.aoMudar,
    this.rotulo,
    this.semente = 1,
    this.compacto = false,
  });

  final TextEditingController controlador;
  final String? dica, rotulo;
  final TextInputType teclado;
  final int linhas;
  final double? largura;
  final bool travado;

  /// Cor da borda (verde/vermelho depois de conferir).
  final Color? cor;
  final VoidCallback? aoMudar;
  final int semente;

  /// Cabe no meio de uma frase (lacunas): menos altura e sem rascunho.
  final bool compacto;

  @override
  State<CampoDeResposta> createState() => _CampoDeRespostaState();
}

class _CampoDeRespostaState extends State<CampoDeResposta> {
  final _foco = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controlador.addListener(_mudou);
    _foco.addListener(_mudou);
  }

  @override
  void dispose() {
    widget.controlador.removeListener(_mudou);
    _foco.dispose();
    super.dispose();
  }

  void _mudou() {
    if (mounted) setState(() {});
    widget.aoMudar?.call();
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final base = DefaultTextStyle.of(context).style;
    final vazio = widget.controlador.text.isEmpty;
    Widget campo = Moldura(
      fundo: c.cartao,
      borda: widget.cor ?? (_foco.hasFocus ? c.roxo : c.linha),
      larguraBorda: 2,
      raio: widget.compacto ? 8 : 12,
      rascunho: widget.compacto ? false : null,
      semente: widget.semente,
      padding: EdgeInsets.symmetric(horizontal: widget.compacto ? 8 : 14, vertical: widget.compacto ? 3 : 10),
      child: Stack(children: [
        if (vazio && widget.dica != null) Positioned.fill(child: IgnorePointer(child: Text(widget.dica!, style: base.copyWith(color: c.suave.withValues(alpha: .7))))),
        EditableText(
          controller: widget.controlador,
          focusNode: _foco,
          readOnly: widget.travado,
          style: base.copyWith(color: c.tinta),
          cursorColor: c.roxo,
          backgroundCursorColor: c.linha,
          selectionColor: c.roxo.withValues(alpha: .3),
          keyboardType: widget.teclado,
          maxLines: widget.linhas == 1 ? 1 : null,
          minLines: widget.linhas,
          autocorrect: false,
          onTapOutside: (_) => _foco.unfocus(),
        ),
      ]),
    );
    campo = Semantics(textField: true, label: widget.rotulo ?? widget.dica, child: campo);
    if (widget.largura != null) campo = SizedBox(width: widget.largura, child: campo);
    return GestureDetector(onTap: () => _foco.requestFocus(), child: campo);
  }
}
