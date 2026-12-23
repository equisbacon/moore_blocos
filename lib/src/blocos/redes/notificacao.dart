import 'package:flutter/widgets.dart';

import '../../comum/moldura.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/cores_blocos.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class DefNotificacao extends DefinicaoDeBloco {
  const DefNotificacao();
  @override
  String get tipo => 'notificacao';
  @override
  String get nome => 'Notificação de celular';
  @override
  String get grupo => 'Gêneros falsos';
  @override
  String get descricao => 'Aviso que "cai" na tela. Bom para abrir cena.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('app', TipoDeCampo.texto, nota: 'nome do aplicativo; a inicial vira o ícone'),
        ParametroDeBloco('titulo', TipoDeCampo.textoRico),
        ParametroDeBloco('texto', TipoDeCampo.textoRico),
        ParametroDeBloco('cor', TipoDeCampo.cor, padrao: 'roxo', nota: 'cor do ícone'),
        ParametroDeBloco('quando', TipoDeCampo.texto, padrao: 'agora'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => NotificacaoDeCelular(
        app: lerTexto(b['app']) ?? '',
        titulo: lerTexto(b['titulo']) ?? '',
        texto: lerTexto(b['texto']) ?? '',
        cor: lerTexto(b['cor']),
        quando: lerTexto(b['quando']) ?? 'agora',
        semente: sementeDe(b.id),
      );
}

class NotificacaoDeCelular extends StatelessWidget {
  const NotificacaoDeCelular({super.key, this.app = '', this.titulo = '', this.texto = '', this.cor, this.quando = 'agora', this.semente = 1});
  final String app, titulo, texto, quando;
  final String? cor;
  final int semente;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final fs = (corpo * .85).clamp(13.0, 16.0);
    final reduzir = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final corIcone = (cor == null ? null : lerCorCss(cor!)) ?? c.roxo;
    final fundo = c.escuro ? const Color(0xF23A3A3E) : const Color(0xF2F5F5F7);
    final cartao = Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: DefaultTextStyle(
          style: FonteBloco.rede.estilo(tamanho: fs, cor: c.tinta, altura: 1.35),
          child: Moldura(
            fundo: fundo,
            borda: c.linha,
            larguraBorda: 1.2,
            raio: 20,
            sombraSuave: true,
            semente: semente,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: corIcone, borderRadius: BorderRadius.circular(10)),
                child: Text(app.isEmpty ? '!' : app.characters.first.toUpperCase(), style: const TextStyle(color: Color(0xFFFFFFFF), fontWeight: FontWeight.w800, fontSize: 18, height: 1)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                  Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Flexible(child: Text(app, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: fs * .86, color: c.suave))),
                    const SizedBox(width: 8),
                    Text(quando, style: TextStyle(fontSize: fs * .86, color: c.suave)),
                  ]),
                  if (titulo.isNotEmpty) DefaultTextStyle.merge(style: const TextStyle(fontWeight: FontWeight.w700), child: TextoRico(titulo)),
                  if (texto.isNotEmpty) TextoRico(texto),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
    if (reduzir) return cartao;
    // Cai de cima e quase passa do ponto, como o aviso de verdade.
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: const Cubic(.2, 1.4, .4, 1),
      child: cartao,
      builder: (context, v, filho) => Opacity(opacity: (v * 2).clamp(0.0, 1.0), child: Transform.translate(offset: Offset(0, -46 * (1 - v)), child: filho)),
    );
  }
}
