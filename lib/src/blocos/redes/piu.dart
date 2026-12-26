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
import '../../tema/cores_blocos.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';
import 'pessoas.dart';

/// Um post (ou resposta) do Y. Contadores podem ser número ou texto ("2,1 mil").
class PostDoY {
  const PostDoY({
    this.quem,
    this.nome,
    this.usuario,
    this.quando = '2 h',
    this.texto = '',
    this.imagem,
    this.curtidas = 0,
    this.repiu = 0,
    this.views = '1 mil',
    this.verificado = false,
    this.respostas = const [],
  });

  final String? quem, nome, usuario;
  final String quando, texto;
  final Object? imagem, curtidas, repiu, views;
  final bool verificado;
  final List<PostDoY> respostas;

  factory PostDoY.deJson(Map<String, Object?> m) => PostDoY(
        quem: lerTexto(m['quem']),
        nome: lerTexto(m['nome']),
        usuario: lerTexto(m['usuario']),
        quando: lerTexto(m['quando']) ?? '2 h',
        texto: lerTexto(m['texto']) ?? '',
        imagem: m['imagem'],
        curtidas: m['curtidas'] ?? 0,
        repiu: m['repiu'] ?? 0,
        views: m['views'] ?? '1 mil',
        verificado: lerBool(m['verificado']),
        respostas: [for (final r in lerLista(m['respostas'])) PostDoY.deJson(lerMapa(r))],
      );
}

class DefPiu extends DefinicaoDeBloco {
  const DefPiu();
  @override
  String get tipo => 'piu';
  @override
  List<String> get apelidos => const ['y'];
  @override
  String get nome => 'Post curto (estilo Y)';
  @override
  String get grupo => 'Gêneros falsos';
  @override
  String get descricao => 'Post com autor, texto, mídia, números e respostas, na rede de mentira chamada Y. O toque no coração curte.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('quem', TipoDeCampo.texto, nota: 'personagem (fernanda, matheus, moore, teo, antonio, ivone, geraldo, newton) ou nome livre'),
        ParametroDeBloco('nome', TipoDeCampo.texto, nota: 'sobrescreve o nome do personagem'),
        ParametroDeBloco('usuario', TipoDeCampo.texto, nota: 'sobrescreve o @ do personagem'),
        ParametroDeBloco('quando', TipoDeCampo.texto, padrao: '2 h'),
        ParametroDeBloco('texto', TipoDeCampo.textoRico),
        ParametroDeBloco('imagem', TipoDeCampo.asset, nota: 'nome de ilustração do catálogo ou arquivo'),
        ParametroDeBloco('curtidas', TipoDeCampo.qualquer, nota: 'número ou texto'),
        ParametroDeBloco('repiu', TipoDeCampo.qualquer, nota: 'número ou texto'),
        ParametroDeBloco('views', TipoDeCampo.qualquer, padrao: '1 mil'),
        ParametroDeBloco('verificado', TipoDeCampo.bool, padrao: false),
        ParametroDeBloco('respostas', TipoDeCampo.lista, nota: 'post[] (mesma estrutura, sem números)'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => PostCurtoY(post: PostDoY.deJson(b.dados), semente: sementeDe(b.id));
}

String _conta(Object? v) => v is num ? formatarNumero(v) : (lerTexto(v) ?? '0');

class PostCurtoY extends StatefulWidget {
  const PostCurtoY({super.key, required this.post, this.semente = 1});
  final PostDoY post;
  final int semente;

  @override
  State<PostCurtoY> createState() => _PostCurtoYState();
}

class _PostCurtoYState extends State<PostCurtoY> {
  bool _curtiu = false;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final p = widget.post;
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final fs = (corpo * .88).clamp(13.0, 17.0);
    final base = FonteBloco.rede.estilo(tamanho: fs, cor: c.tinta, altura: 1.4);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: DefaultTextStyle(
          style: base,
          child: Moldura(
            fundo: c.cartao,
            borda: c.linha,
            larguraBorda: 1.5,
            raio: 16,
            semente: widget.semente,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              _linha(context, c, p, fs, resposta: false),
              if (p.respostas.isNotEmpty) ...[
                const SizedBox(height: 10),
                Container(height: 1, color: c.linha),
                const SizedBox(height: 10),
                for (var i = 0; i < p.respostas.length; i++)
                  Padding(padding: EdgeInsets.only(bottom: i == p.respostas.length - 1 ? 0 : 10), child: _linha(context, c, p.respostas[i], fs, resposta: true)),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  Widget _linha(BuildContext context, CoresBlocos c, PostDoY p, double fs, {required bool resposta}) {
    final pessoa = pessoaDe(p.quem);
    final nome = p.nome ?? pessoa.nome;
    final usuario = p.usuario ?? pessoa.usuario;
    final verificado = p.verificado || pessoa.verificado;
    final av = resposta ? 36.0 : 44.0;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AvatarDePessoa(p.quem, tamanho: av),
      const SizedBox(width: 10),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text.rich(
            TextSpan(children: [
              TextSpan(text: nome, style: const TextStyle(fontWeight: FontWeight.w700)),
              if (verificado)
                WidgetSpan(
                  alignment: PlaceholderAlignment.middle,
                  child: Padding(
                    padding: const EdgeInsets.only(left: 4, right: 2),
                    child: Container(
                      width: 15,
                      height: 15,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(shape: BoxShape.circle, color: c.roxo),
                      child: const IconeDesenhado(TipoDeIcone.verificado, tamanho: 9),
                    ),
                  ),
                ),
              TextSpan(text: ' $usuario · ${p.quando}', style: TextStyle(color: c.suave)),
            ]),
            softWrap: true,
          ),
          if (p.texto.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 2, bottom: 6), child: TextoRico(p.texto)),
          if (p.imagem != null)
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 8),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: DecoratedBox(
                  decoration: BoxDecoration(border: Border.all(color: c.linha), borderRadius: BorderRadius.circular(14)),
                  child: ClipRRect(borderRadius: BorderRadius.circular(13), child: imagemOuIlustracao(context, p.imagem, alt: 'imagem do post')),
                ),
              ),
            ),
          if (!resposta) _acoes(c, p, fs),
        ]),
      ),
    ]);
  }

  Widget _acoes(CoresBlocos c, PostDoY p, double fs) {
    Widget botao(TipoDeIcone ic, String? n, String rotulo, {Color? cor, VoidCallback? aoTocar, Key? chave}) => Semantics(
          button: true,
          label: rotulo,
          child: GestureDetector(
            key: chave,
            behavior: HitTestBehavior.opaque,
            onTap: aoTocar,
            child: SizedBox(
              height: 34,
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                IconeDesenhado(ic, cor: cor ?? c.suave, tamanho: fs * 1.15),
                if (n != null) ...[
                  const SizedBox(width: 5),
                  Text(n, style: TextStyle(fontSize: fs * .92, color: cor ?? c.suave)),
                ],
              ]),
            ),
          ),
        );
    // Cada botão ocupa a sua fatia e encolhe se faltar largura (celular estreito).
    Widget cabe(Widget b) => Expanded(child: Align(alignment: Alignment.centerLeft, child: FittedBox(fit: BoxFit.scaleDown, alignment: Alignment.centerLeft, child: b)));
    const rosa = Color(0xFFE0245E);
    final curtidas = p.curtidas;
    final textoCurtidas = curtidas is num ? _conta(curtidas + (_curtiu ? 1 : 0)) : _conta(curtidas);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 380),
      child: Row(children: [
        cabe(botao(TipoDeIcone.comentario, '${p.respostas.length}', 'Respostas')),
        cabe(botao(TipoDeIcone.repostar, _conta(p.repiu), 'Repostar')),
        cabe(botao(
          _curtiu ? TipoDeIcone.coracaoCheio : TipoDeIcone.coracao,
          textoCurtidas,
          _curtiu ? 'Descurtir' : 'Curtir',
          cor: _curtiu ? rosa : null,
          chave: const ValueKey('curtir'),
          aoTocar: () {
            AmbienteDaLicao.tocar(context, Efeito.pegar);
            setState(() => _curtiu = !_curtiu);
          },
        )),
        cabe(botao(TipoDeIcone.visualizacoes, _conta(p.views), 'Visualizações')),
        botao(TipoDeIcone.compartilhar, null, 'Compartilhar'),
      ]),
    );
  }
}
