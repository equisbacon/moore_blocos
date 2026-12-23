import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/ilustracoes.dart';
import '../../comum/icones.dart';
import '../../comum/moldura.dart';
import '../../comum/numeros.dart';
import '../../licao/ambiente.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';
import 'pessoas.dart';

class ComentarioDoInsta {
  const ComentarioDoInsta(this.quem, this.texto);
  final String? quem;
  final String texto;
}

class DefFotogram extends DefinicaoDeBloco {
  const DefFotogram();
  @override
  String get tipo => 'fotogram';
  @override
  List<String> get apelidos => const ['insta'];
  @override
  String get nome => 'Post de foto (estilo Insta)';
  @override
  String get grupo => 'Gêneros falsos';
  @override
  String get descricao => 'Post com carrossel, curtidas, legenda e comentários, na rede de mentira chamada Insta.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('quem', TipoDeCampo.texto, nota: 'personagem ou nome livre'),
        ParametroDeBloco('local', TipoDeCampo.texto),
        ParametroDeBloco('imagens', TipoDeCampo.lista, nota: 'ilustração[] (["pizza", 8, 300] ou nome de arquivo); mais de 1 vira carrossel'),
        ParametroDeBloco('curtidas', TipoDeCampo.qualquer, nota: 'número ou texto'),
        ParametroDeBloco('legenda', TipoDeCampo.textoRico),
        ParametroDeBloco('comentarios', TipoDeCampo.lista, nota: '{quem, texto}[]'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => PostInsta(
        quem: lerTexto(b['quem']),
        local: lerTexto(b['local']) ?? '',
        imagens: lerLista(b['imagens']),
        curtidas: b['curtidas'] ?? 0,
        legenda: lerTexto(b['legenda']) ?? '',
        comentarios: [for (final c in lerLista(b['comentarios'])) ComentarioDoInsta(lerTexto(lerMapa(c)['quem']), lerTexto(lerMapa(c)['texto']) ?? '')],
        semente: sementeDe(b.id),
      );
}

/// Texto de legenda ou comentário em linha com o nome de quem escreveu.
Widget _comNome(String nome, String texto, TextStyle base, Color corNome) {
  final simples = !texto.contains('<') && !texto.contains(r'$');
  if (simples) {
    return Text.rich(TextSpan(children: [
      TextSpan(text: nome, style: TextStyle(fontWeight: FontWeight.w700, color: corNome)),
      TextSpan(text: ' $texto'),
    ]));
  }
  return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text(nome, style: TextStyle(fontWeight: FontWeight.w700, color: corNome)),
    TextoRico(texto),
  ]);
}

class PostInsta extends StatefulWidget {
  const PostInsta({super.key, this.quem, this.local = '', this.imagens = const [], this.curtidas = 0, this.legenda = '', this.comentarios = const [], this.semente = 1});
  final String? quem;
  final String local, legenda;
  final List<Object?> imagens;
  final Object? curtidas;
  final List<ComentarioDoInsta> comentarios;
  final int semente;

  @override
  State<PostInsta> createState() => _PostInstaState();
}

class _PostInstaState extends State<PostInsta> {
  final _pagina = PageController();
  int _atual = 0;
  bool _curtiu = false, _salvou = false;

  @override
  void dispose() {
    _pagina.dispose();
    super.dispose();
  }

  void _ir(int i) {
    final n = widget.imagens.length;
    if (i < 0 || i >= n) return;
    final reduzir = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduzir) {
      _pagina.jumpToPage(i);
    } else {
      _pagina.animateToPage(i, duration: const Duration(milliseconds: 280), curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final fs = (corpo * .85).clamp(13.0, 16.0);
    final base = FonteBloco.rede.estilo(tamanho: fs, cor: c.tinta, altura: 1.4);
    final pessoa = pessoaDe(widget.quem);
    final usuario = pessoa.usuario.startsWith('@') ? pessoa.usuario.substring(1) : pessoa.usuario;
    final n = widget.imagens.length;
    const rosa = Color(0xFFE1306C);
    final curtidas = widget.curtidas;
    final textoCurtidas = curtidas is num ? formatarNumero(curtidas + (_curtiu ? 1 : 0)) : (lerTexto(curtidas) ?? '0');

    Widget icone(TipoDeIcone t, String rotulo, {Color? cor, VoidCallback? aoTocar, Key? chave}) => Semantics(
          button: true,
          label: rotulo,
          child: GestureDetector(
            key: chave,
            behavior: HitTestBehavior.opaque,
            onTap: aoTocar,
            child: SizedBox(width: 36, height: 36, child: Center(child: IconeDesenhado(t, cor: cor ?? c.tinta, tamanho: 24))),
          ),
        );

    Widget seta(bool esquerda) => Positioned(
          top: 0,
          bottom: 0,
          left: esquerda ? 8 : null,
          right: esquerda ? null : 8,
          child: Center(
            child: Visibility(
              visible: esquerda ? _atual > 0 : _atual < n - 1,
              maintainSize: true,
              maintainAnimation: true,
              maintainState: true,
              child: Semantics(
                button: true,
                label: esquerda ? 'Foto anterior' : 'Próxima foto',
                child: GestureDetector(
                  key: ValueKey(esquerda ? 'anterior' : 'proxima'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _ir(_atual + (esquerda ? -1 : 1)),
                  child: Container(
                    width: 30,
                    height: 30,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xCCFFFFFF)),
                    child: IconeDesenhado(esquerda ? TipoDeIcone.chevEsq : TipoDeIcone.chevDir, cor: const Color(0xFF222222), tamanho: 18),
                  ),
                ),
              ),
            ),
          ),
        );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: DefaultTextStyle(
          style: base,
          child: Moldura(
            fundo: c.cartao,
            borda: c.linha,
            larguraBorda: 1.5,
            raio: 12,
            semente: widget.semente,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Row(children: [
                  AvatarDePessoa(widget.quem, tamanho: 30, anel: rosa),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(usuario, style: const TextStyle(fontWeight: FontWeight.w700)),
                      if (widget.local.isNotEmpty) Text(widget.local, style: TextStyle(fontSize: fs * .85, color: c.suave, height: 1.2)),
                    ]),
                  ),
                  IconeDesenhado(TipoDeIcone.mais, cor: c.suave, tamanho: 20),
                ]),
              ),
              if (n > 0)
                AspectRatio(
                  aspectRatio: 1,
                  child: Semantics(
                    container: true,
                    label: 'Foto ${_atual + 1} de $n',
                    child: Stack(children: [
                    Positioned.fill(
                      child: ScrollConfiguration(
                        behavior: ScrollConfiguration.of(context).copyWith(dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse, PointerDeviceKind.trackpad, PointerDeviceKind.stylus}),
                        child: PageView(
                          controller: _pagina,
                          onPageChanged: (i) => setState(() => _atual = i),
                          children: [
                            for (final spec in widget.imagens)
                              ColoredBox(color: c.narracao, child: Padding(padding: const EdgeInsets.all(12), child: Center(child: imagemOuIlustracao(context, spec, alt: 'foto do post')))),
                          ],
                        ),
                      ),
                    ),
                    if (n > 1) ...[seta(true), seta(false)],
                  ]),
                  ),
                ),
              if (n > 1)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
                  child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                    for (var i = 0; i < n; i++)
                      Container(
                        width: 6,
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(shape: BoxShape.circle, color: i == _atual ? const Color(0xFF3897F0) : c.linha),
                      ),
                  ]),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(children: [
                  icone(
                    _curtiu ? TipoDeIcone.coracaoCheio : TipoDeIcone.coracao,
                    _curtiu ? 'Descurtir' : 'Curtir',
                    cor: _curtiu ? rosa : null,
                    chave: const ValueKey('curtir'),
                    aoTocar: () {
                      AmbienteDaLicao.tocar(context, Efeito.pegar);
                      setState(() => _curtiu = !_curtiu);
                    },
                  ),
                  icone(TipoDeIcone.comentario, 'Comentar'),
                  icone(TipoDeIcone.enviar, 'Enviar'),
                  const Spacer(),
                  icone(
                    _salvou ? TipoDeIcone.salvoCheio : TipoDeIcone.salvar,
                    _salvou ? 'Remover dos salvos' : 'Salvar',
                    chave: const ValueKey('salvar'),
                    aoTocar: () => setState(() => _salvou = !_salvou),
                  ),
                ]),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 12, 12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('$textoCurtidas curtidas', style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (widget.legenda.isNotEmpty) _comNome(usuario, widget.legenda, base, c.tinta),
                  for (final cm in widget.comentarios)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: DefaultTextStyle.merge(
                        style: TextStyle(fontSize: fs * .95, color: c.suave),
                        child: _comNome(_nomeDe(cm.quem), cm.texto, base, c.tinta),
                      ),
                    ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }

  static String _nomeDe(String? quem) {
    final u = pessoaDe(quem).usuario;
    return u.startsWith('@') ? u.substring(1) : u;
  }
}
