import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../blocos/redes/pessoas.dart';
import '../comum/icones.dart';
import '../comum/ilustracoes.dart';
import '../licao/ambiente.dart';
import '../licao/estado.dart';
import '../modelo/bloco.dart';
import '../modelo/licao.dart';
import '../modelo/valores.dart';
import '../registro/bloco_view.dart';
import '../registro/definicao.dart';
import '../tema/cores_blocos.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';
import '../texto/texto_rico.dart';
import 'comum.dart';
import 'definicao.dart';

/// Texto padrão das páginas de rede: Inter, como no catálogo.
TextStyle _inter(CoresBlocos c, double k, {double tamanho = 16, double altura = 1.6}) => FonteBloco.rede.estilo(tamanho: tamanho * k, cor: c.tinta, altura: altura);

// ---------------------------------------------------------------- blog

/// Post de blog: barra de navegação, capa, tags, autor, blocos e comentários.
class DefBlog extends DefinicaoDePagina {
  const DefBlog();

  @override
  String get tipo => 'blog';
  @override
  String get nome => 'Blog';
  @override
  String get subtitulo => 'post com comentários';
  @override
  String get descricao => 'Nome do blog e menu no alto, capa com o personagem, tags, título, autor, os blocos do post e os comentários.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('blog', TipoDeCampo.texto, obrigatorio: true, nota: 'nome do blog'),
        ParametroDeBloco('menu', TipoDeCampo.texto, padrao: 'sobre · arquivo'),
        ParametroDeBloco('capa', TipoDeCampo.qualquer, nota: 'pose do catálogo (matB) ou ilustração'),
        ParametroDeBloco('tags', TipoDeCampo.lista, nota: 'texto[]'),
        ParametroDeBloco('titulo', TipoDeCampo.textoRico, obrigatorio: true),
        ParametroDeBloco('autor', TipoDeCampo.texto, nota: 'personagem'),
        ParametroDeBloco('data', TipoDeCampo.texto),
        ParametroDeBloco('leitura', TipoDeCampo.texto),
        ParametroDeBloco('blocos', TipoDeCampo.blocos, nota: 'os blocos do post (campo `blocos` da página)'),
        ParametroDeBloco('comentarios', TipoDeCampo.lista, nota: '{quem, quando, texto}[]'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => _Blog(pagina: pagina, contexto: contexto);
}

class _Blog extends StatelessWidget {
  const _Blog({required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final d = pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final fundo = c.escuro ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF);
    final autor = lerTexto(d['autor']);
    final por = [pessoaDe(autor).nome, lerTexto(d['data']), lerTexto(d['leitura'])].where((e) => e != null && e.isNotEmpty).join(' · ');
    final coments = lerLista(d['comentarios']);
    final capa = d['capa'];

    final nav = Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.linha))),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Flexible(child: Text(lerTexto(d['blog']) ?? '', style: FonteBloco.rede.estilo(tamanho: 16 * k, cor: c.tinta, peso: FontWeight.w800))),
        const SizedBox(width: 10),
        Text(lerTexto(d['menu']) ?? 'sobre · arquivo', style: FonteBloco.rede.estilo(tamanho: 13 * k, cor: c.suave, peso: FontWeight.w500)),
      ]),
    );

    final hero = ClipRect(
      child: Container(
        height: 170,
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFF1C24A), Color(0xFFF08A3C)])),
        child: Stack(children: [
          if (capa != null)
            Positioned(
              right: 18,
              top: 14,
              child: _CapaDoBlog(capa: capa),
            ),
        ]),
      ),
    );

    final tags = Wrap(spacing: 6, runSpacing: 6, children: [
      for (final t in lerLista(d['tags']))
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(color: c.narracao, borderRadius: BorderRadius.circular(999)),
          child: Text('${lerTexto(t)}', style: FonteBloco.rede.estilo(tamanho: 12 * k, cor: c.roxoTexto, peso: FontWeight.w700)),
        ),
    ]);

    final artigo = Padding(
      padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        tags,
        Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 6),
          child: DefaultTextStyle.merge(
            style: FonteBloco.rede.estilo(tamanho: 26 * k, cor: c.tinta, peso: FontWeight.w800, altura: 1.12),
            child: TextoRico(lerTexto(d['titulo']) ?? ''),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(children: [
            AvatarDePessoa(autor, tamanho: 30),
            const SizedBox(width: 8),
            Expanded(child: Text(por, style: FonteBloco.rede.estilo(tamanho: 13 * k, cor: c.suave, altura: 1.3))),
          ]),
        ),
        // Os blocos do post são os `blocos` da página, como em toda página.
        ListaDeBlocos(pagina.blocos),
      ]),
    );

    final comentarios = Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: c.linha))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Text('${coments.length} comentário${coments.length == 1 ? '' : 's'}', style: FonteBloco.rede.estilo(tamanho: 16 * k, cor: c.tinta, peso: FontWeight.w700)),
        for (final x in coments)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: _Comentario(
              quem: lerTexto(lerMapa(x)['quem']),
              quando: lerTexto(lerMapa(x)['quando']) ?? '',
              texto: lerTexto(lerMapa(x)['texto']) ?? '',
              k: k,
            ),
          ),
      ]),
    );

    return PaginaSimples(
      contexto: contexto,
      padding: const EdgeInsets.only(bottom: 40),
      fundo: (f) => ColoredBox(color: fundo, child: f),
      child: DefaultTextStyle(
        style: _inter(c, k),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [nav, hero, artigo, comentarios]),
      ),
    );
  }
}

class _CapaDoBlog extends StatelessWidget {
  const _CapaDoBlog({required this.capa});
  final Object capa;

  @override
  Widget build(BuildContext context) {
    final nome = capa is List && (capa as List).isNotEmpty ? '${(capa as List).first}' : '$capa';
    if (ilustracoesDoCatalogo.contains(nome)) return SizedBox(width: 130, child: imagemOuIlustracao(context, capa));
    return figuraDaPose(context, nome, largura: 112);
  }
}

class _Comentario extends StatelessWidget {
  const _Comentario({required this.quem, required this.quando, required this.texto, required this.k});
  final String? quem;
  final String quando, texto;
  final double k;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AvatarDePessoa(quem, tamanho: 32),
      const SizedBox(width: 8),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text.rich(TextSpan(children: [
            TextSpan(text: pessoaDe(quem).nome, style: const TextStyle(fontWeight: FontWeight.w700)),
            TextSpan(text: '  $quando', style: TextStyle(color: c.suave, fontSize: 12 * k)),
          ]), style: _inter(c, k, tamanho: 14.5, altura: 1.4)),
          DefaultTextStyle.merge(style: _inter(c, k, tamanho: 14.5, altura: 1.4), child: TextoRico(texto)),
        ]),
      ),
    ]);
  }
}

// --------------------------------------------------------------- vídeo

/// Página de vídeo (estilo de plataforma de vídeos): player, canal, ações,
/// descrição com capítulos e comentários com respostas.
class DefVideoPagina extends DefinicaoDePagina {
  const DefVideoPagina();

  @override
  String get tipo => 'video';
  @override
  String get nome => 'Vídeo';
  @override
  String get subtitulo => 'plataforma de vídeos';
  @override
  String get descricao => 'O bloco de vídeo no alto, título, visualizações, canal com Inscrever-se, curtir/compartilhar/salvar, descrição com capítulos e comentários.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('video', TipoDeCampo.objeto, obrigatorio: true, nota: 'dados do bloco video (capa, duracao, legendas, pausas)'),
        ParametroDeBloco('titulo', TipoDeCampo.textoRico, obrigatorio: true),
        ParametroDeBloco('views', TipoDeCampo.texto),
        ParametroDeBloco('quando', TipoDeCampo.texto),
        ParametroDeBloco('likes', TipoDeCampo.texto),
        ParametroDeBloco('canal', TipoDeCampo.texto, nota: 'personagem do canal'),
        ParametroDeBloco('nomeCanal', TipoDeCampo.texto),
        ParametroDeBloco('inscritos', TipoDeCampo.texto),
        ParametroDeBloco('descricao', TipoDeCampo.textoRico),
        ParametroDeBloco('capitulos', TipoDeCampo.lista, nota: 'texto[] ("0:06 Pergunta")'),
        ParametroDeBloco('comentarios', TipoDeCampo.lista, nota: '{quem, quando, texto, likes, resposta?: {quem, texto}}[]'),
      ];

  @override
  Iterable<Bloco> blocos(Pagina p) => [blocoDe('video', lerMapa(p.dados['video']), id: '${p.id}-video')];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => _PaginaDeVideo(pagina: pagina, contexto: contexto);
}

class _PaginaDeVideo extends StatefulWidget {
  const _PaginaDeVideo({required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  State<_PaginaDeVideo> createState() => _VideoState();
}

class _VideoState extends State<_PaginaDeVideo> {
  bool _inscrito = false, _curtiu = false, _salvou = false;

  void _evento(String nome) => AmbienteDaLicao.maybeDe(context)?.estado.emitir(EventoDaLicao(widget.pagina.id, nome));

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final d = widget.pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final fundo = c.escuro ? const Color(0xFF0F0F0F) : const Color(0xFFFFFFFF);
    final coments = lerLista(d['comentarios']);
    final canal = lerTexto(d['canal']);
    final caps = [for (final x in lerLista(d['capitulos'])) '$x'];
    final views = lerTexto(d['views']) ?? '';
    final meta = [if (views.isNotEmpty) '$views visualizações', lerTexto(d['quando'])].where((e) => e != null && e.isNotEmpty).join(' · ');

    Widget pilula(Widget icone, String texto, bool ligado, VoidCallback aoTocar) => Semantics(
          button: true,
          toggled: ligado,
          label: texto,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: aoTocar,
            behavior: HitTestBehavior.opaque,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(color: ligado ? c.roxo : c.narracao, borderRadius: BorderRadius.circular(999)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                icone,
                const SizedBox(width: 5),
                Text(texto, style: FonteBloco.rede.estilo(tamanho: 13 * k, cor: ligado ? const Color(0xFFFFFFFF) : c.tinta, peso: FontWeight.w600)),
              ]),
            ),
          ),
        );

    final info = Padding(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        DefaultTextStyle.merge(
          style: FonteBloco.rede.estilo(tamanho: 17 * k, cor: c.tinta, peso: FontWeight.w700, altura: 1.3),
          child: TextoRico(lerTexto(d['titulo']) ?? ''),
        ),
        const SizedBox(height: 6),
        Text(meta, style: FonteBloco.rede.estilo(tamanho: 13 * k, cor: c.suave)),
        const SizedBox(height: 10),
        Row(children: [
          AvatarDePessoa(canal, tamanho: 36),
          const SizedBox(width: 8),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(lerTexto(d['nomeCanal']) ?? pessoaDe(canal).nome, style: FonteBloco.rede.estilo(tamanho: 13.5 * k, cor: c.tinta, peso: FontWeight.w700, altura: 1.2)),
              Text('${lerTexto(d['inscritos']) ?? ''} inscritos', style: FonteBloco.rede.estilo(tamanho: 12 * k, cor: c.suave, altura: 1.2)),
            ]),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            toggled: _inscrito,
            label: _inscrito ? 'Inscrito' : 'Inscrever-se',
            excludeSemantics: true,
            child: GestureDetector(
              onTap: () {
                setState(() => _inscrito = !_inscrito);
                _evento(_inscrito ? 'inscreveu' : 'desinscreveu');
              },
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(color: _inscrito ? c.narracao : c.tinta, borderRadius: BorderRadius.circular(999)),
                child: Text(_inscrito ? 'Inscrito' : 'Inscrever-se', style: FonteBloco.rede.estilo(tamanho: 13 * k, cor: _inscrito ? c.tinta : c.fundo, peso: FontWeight.w700)),
              ),
            ),
          ),
        ]),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              pilula(IconeDesenhado(TipoDeIcone.joinha, cor: _curtiu ? const Color(0xFFFFFFFF) : c.tinta, tamanho: 16), lerTexto(d['likes']) ?? 'Curtir', _curtiu, () => setState(() => _curtiu = !_curtiu)),
              const SizedBox(width: 6),
              pilula(IconeDesenhado(TipoDeIcone.compartilhar, cor: c.tinta, tamanho: 16), 'Compartilhar', false, () => _evento('compartilhou')),
              const SizedBox(width: 6),
              pilula(IconeDesenhado(_salvou ? TipoDeIcone.salvoCheio : TipoDeIcone.salvar, cor: _salvou ? const Color(0xFFFFFFFF) : c.tinta, tamanho: 16), 'Salvar', _salvou, () => setState(() => _salvou = !_salvou)),
            ]),
          ),
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: c.narracao, borderRadius: BorderRadius.circular(12)),
          child: DefaultTextStyle(
            style: FonteBloco.rede.estilo(tamanho: 13.5 * k, cor: c.tinta, altura: 1.45),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              TextoRico(lerTexto(d['descricao']) ?? ''),
              if (caps.isNotEmpty) const SizedBox(height: 6),
              for (final cap in caps)
                Padding(padding: const EdgeInsets.only(top: 4), child: Text(cap, style: FonteBloco.rede.estilo(tamanho: 13.5 * k, cor: c.roxoTexto, peso: FontWeight.w700))),
            ]),
          ),
        ),
      ]),
    );

    Widget resposta(Map<String, Object?> x, {bool aninhada = false}) => Padding(
          padding: EdgeInsets.only(top: aninhada ? 8 : 10),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AvatarDePessoa(lerTexto(x['quem']), tamanho: aninhada ? 26 : 32),
            const SizedBox(width: 8),
            Expanded(
              child: DefaultTextStyle(
                style: FonteBloco.rede.estilo(tamanho: 14 * k, cor: c.tinta, altura: 1.4),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text(
                    [pessoaDe(lerTexto(x['quem'])).usuario, lerTexto(x['quando'])].where((e) => e != null && e.isNotEmpty).join(' · '),
                    style: FonteBloco.rede.estilo(tamanho: 12 * k, cor: c.suave, altura: 1.3),
                  ),
                  TextoRico(lerTexto(x['texto']) ?? ''),
                  if (!aninhada)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        IconeDesenhado(TipoDeIcone.joinha, cor: c.suave, tamanho: 13),
                        const SizedBox(width: 4),
                        Text('${lerTexto(x['likes']) ?? 0} · Responder', style: FonteBloco.rede.estilo(tamanho: 12 * k, cor: c.suave)),
                      ]),
                    ),
                  if (x['resposta'] is Map) resposta(lerMapa(x['resposta']), aninhada: true),
                ]),
              ),
            ),
          ]),
        );

    final comentarios = Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 14, 12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Text('Comentários ${coments.length}', style: FonteBloco.rede.estilo(tamanho: 15 * k, cor: c.tinta, peso: FontWeight.w700)),
        for (final x in coments) resposta(lerMapa(x)),
      ]),
    );

    return PaginaSimples(
      contexto: widget.contexto,
      padding: const EdgeInsets.only(bottom: 40),
      fundo: (f) => ColoredBox(color: fundo, child: f),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        BlocoView(blocoDe('video', lerMapa(d['video']), id: '${widget.pagina.id}-video')),
        info,
        comentarios,
      ]),
    );
  }
}

// ---------------------------------------------------------------- feed

/// Feed de fotos: faixa de stories e posts do Insta.
class DefFeed extends DefinicaoDePagina {
  const DefFeed();

  @override
  String get tipo => 'feed';
  @override
  String get nome => 'Feed de fotos';
  @override
  String get subtitulo => 'rede de fotos';
  @override
  String get descricao => 'Faixa de stories com anel colorido e, abaixo, posts do bloco fotogram (Insta) um sobre o outro.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('stories', TipoDeCampo.lista, nota: 'personagem[]'),
        ParametroDeBloco('posts', TipoDeCampo.lista, obrigatorio: true, nota: 'dados do bloco fotogram[]'),
      ];

  @override
  Iterable<Bloco> blocos(Pagina p) => [
        for (var i = 0; i < lerLista(p.dados['posts']).length; i++) blocoDe('fotogram', lerMapa(lerLista(p.dados['posts'])[i]), id: '${p.id}-post$i'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => _Feed(pagina: pagina, contexto: contexto);
}

class _Feed extends StatelessWidget {
  const _Feed({required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final d = pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final fundo = c.escuro ? const Color(0xFF000000) : const Color(0xFFFFFFFF);
    final stories = [for (final s in lerLista(d['stories'])) lerTexto(s) ?? ''];
    final posts = lerLista(d['posts']);

    final topo = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text('Insta', style: FonteBloco.hq.estilo(tamanho: 26 * k, cor: c.tinta).copyWith(letterSpacing: 1)),
        Row(mainAxisSize: MainAxisSize.min, children: [
          IconeDesenhado(TipoDeIcone.coracao, cor: c.tinta, tamanho: 24),
          const SizedBox(width: 14),
          IconeDesenhado(TipoDeIcone.enviar, cor: c.tinta, tamanho: 24),
        ]),
      ]),
    );

    final faixa = Container(
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: c.linha))),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (final s in stories)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                AvatarDePessoa(s, tamanho: 50, anel: const Color(0xFFE1306C)),
                const SizedBox(height: 4),
                Text(_curto(pessoaDe(s).usuario), style: FonteBloco.rede.estilo(tamanho: 12 * k, cor: c.tinta)),
              ]),
            ),
        ]),
      ),
    );

    return PaginaSimples(
      contexto: contexto,
      padding: const EdgeInsets.only(bottom: 40),
      fundo: (f) => ColoredBox(color: fundo, child: f),
      child: DefaultTextStyle(
        style: _inter(c, k, tamanho: 15, altura: 1.4),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          topo,
          if (stories.isNotEmpty) faixa,
          for (var i = 0; i < posts.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: BlocoView(blocoDe('fotogram', lerMapa(posts[i]), id: '${pagina.id}-post$i')),
            ),
        ]),
      ),
    );
  }

  /// `@fe.ruiva` vira `fe.ruiva` (até 9 letras), como no catálogo.
  String _curto(String usuario) {
    final s = usuario.startsWith('@') ? usuario.substring(1) : usuario;
    return s.substring(0, math.min(9, s.length));
  }
}
