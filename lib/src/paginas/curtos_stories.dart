import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../blocos/redes/pessoas.dart';
import '../comum/icones.dart';
import '../comum/ilustracoes.dart';
import '../licao/ambiente.dart';
import '../licao/estado.dart';
import '../licao/pagina_view.dart';
import '../modelo/licao.dart';
import '../modelo/valores.dart';
import '../registro/definicao.dart';
import '../tema/cores_blocos.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';
import '../texto/texto_rico.dart';
import 'comum.dart';
import 'definicao.dart';

const _branco = Color(0xFFFFFFFF);
const _fundoEscuro = Color(0xFF120C22);

// --------------------------------------------------------------- curtos

/// Vídeos curtos na vertical, um por tela, para deslizar.
class DefCurtos extends DefinicaoDePagina {
  const DefCurtos();

  @override
  String get tipo => 'curtos';
  @override
  String get nome => 'Vídeo curto vertical';
  @override
  String get subtitulo => 'deslize para cima';
  @override
  String get descricao => 'Telas cheias que se trocam deslizando: fundo em degradê, personagem, frase grande, curtir/comentar/enviar e legenda.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('videos', TipoDeCampo.lista, obrigatorio: true, nota: '{quem, pose, grande?, legenda, likes, coments, cor}[]'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => PaginaDeCurtos(pagina: pagina, contexto: contexto);
}

class PaginaDeCurtos extends StatefulWidget {
  const PaginaDeCurtos({super.key, required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  State<PaginaDeCurtos> createState() => _CurtosState();
}

class _CurtosState extends State<PaginaDeCurtos> with SingleTickerProviderStateMixin implements PassosDaPagina {
  late final List<Map<String, Object?>> _videos = [for (final v in lerLista(widget.pagina.dados['videos'])) lerMapa(v)];
  final _pagina = PageController();
  late final AnimationController _barra = AnimationController(vsync: this, duration: const Duration(seconds: 8));
  int _i = 0;
  final _curtidos = <int>{};

  @override
  bool get temMais => _i < _videos.length - 1;
  @override
  bool get temAnterior => _i > 0;
  @override
  String? get rotuloDoAvancar => temMais ? 'Próximo vídeo' : null;

  @override
  void initState() {
    super.initState();
    widget.contexto.controlador?.ligar(this);
    if (_videos.length <= 1) WidgetsBinding.instance.addPostFrameCallback((_) => widget.contexto.aoMostrarTudo?.call());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _barra.value = .3;
    } else if (!_barra.isAnimating) {
      _barra.repeat(count: 6);
    }
  }

  @override
  void didUpdateWidget(PaginaDeCurtos old) {
    super.didUpdateWidget(old);
    if (old.contexto.controlador != widget.contexto.controlador) {
      old.contexto.controlador?.soltar(this);
      widget.contexto.controlador?.ligar(this);
    }
  }

  @override
  void dispose() {
    widget.contexto.controlador?.soltar(this);
    _barra.dispose();
    _pagina.dispose();
    super.dispose();
  }

  void _mudou(int novo) {
    if (novo == _i) return;
    setState(() => _i = novo);
    final a = AmbienteDaLicao.maybeDe(context);
    a?.estado.emitir(EventoDaLicao(widget.pagina.id, 'video', valores: {'indice': novo}));
    widget.contexto.controlador?.avisar();
    if (!temMais) widget.contexto.aoMostrarTudo?.call();
  }

  void _para(int i) {
    final reduzir = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduzir) {
      _pagina.jumpToPage(i);
    } else {
      _pagina.animateToPage(i, duration: const Duration(milliseconds: 350), curve: Curves.easeOutCubic);
    }
  }

  @override
  bool proximo() {
    if (!temMais) return false;
    _para(_i + 1);
    return true;
  }

  @override
  bool anterior() {
    if (!temAnterior) return false;
    _para(_i - 1);
    return true;
  }

  @override
  void mostrarTudo() => _para(_videos.length - 1);

  @override
  Widget build(BuildContext context) {
    final k = TemaBlocos.tamanhoDe(context) / 17;
    return TemaBlocos.trocar(
      context,
      cores: CoresBlocos.escuroPadrao,
      child: LayoutBuilder(builder: (context, caixa) {
        final alto = caixa.maxHeight.isFinite ? caixa.maxHeight : 640.0;
        return SizedBox(
          height: alto,
          child: ColoredBox(
            color: const Color(0xFF000000),
            child: DefaultTextStyle(
              style: FonteBloco.rede.estilo(tamanho: 14.5 * k, cor: _branco, altura: 1.35),
              child: PageView.builder(
                controller: _pagina,
                scrollDirection: Axis.vertical,
                onPageChanged: _mudou,
                itemCount: _videos.length,
                itemBuilder: (context, i) => _Curto(
                  v: _videos[i],
                  k: k,
                  curtido: _curtidos.contains(i),
                  barra: _barra,
                  aoCurtir: () => setState(() => _curtidos.contains(i) ? _curtidos.remove(i) : _curtidos.add(i)),
                  ultimo: i == _videos.length - 1,
                ),
              ),
            ),
          ),
        );
      }),
    );
  }
}

class _Curto extends StatelessWidget {
  const _Curto({required this.v, required this.k, required this.curtido, required this.barra, required this.aoCurtir, required this.ultimo});
  final Map<String, Object?> v;
  final double k;
  final bool curtido, ultimo;
  final Animation<double> barra;
  final VoidCallback aoCurtir;

  @override
  Widget build(BuildContext context) {
    final quem = lerTexto(v['quem']);
    final cor = lerCorCss(lerTexto(v['cor']) ?? '#8A53FF') ?? const Color(0xFF8A53FF);
    final sombra = [const Shadow(color: Color(0x99000000), blurRadius: 3, offset: Offset(0, 1))];
    Widget lateral(Widget icone, String? rotulo, {VoidCallback? aoTocar, String? semantica}) => Semantics(
          button: aoTocar != null,
          label: semantica ?? rotulo,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: aoTocar,
            behavior: HitTestBehavior.opaque,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(
                width: 44,
                height: 44,
                alignment: Alignment.center,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x29FFFFFF)),
                child: icone,
              ),
              if (rotulo != null && rotulo.isNotEmpty)
                Padding(padding: const EdgeInsets.only(top: 2), child: Text(rotulo, style: FonteBloco.rede.estilo(tamanho: 12 * k, cor: _branco, peso: FontWeight.w700))),
            ]),
          ),
        );

    return Stack(fit: StackFit.expand, children: [
      DecoratedBox(
        decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [cor, _fundoEscuro])),
      ),
      LayoutBuilder(builder: (context, c) {
        final lar = c.maxWidth * .62;
        return Align(
          alignment: const Alignment(0, .12),
          child: SizedBox(width: lar, child: FittedBox(fit: BoxFit.scaleDown, child: figuraDaPose(context, lerTexto(v['pose']), quem: quem, largura: lar))),
        );
      }),
      Align(
        alignment: const Alignment(0, -.55),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Semantics(
            header: true,
            child: Text(
              lerTexto(v['grande']) ?? '',
              textAlign: TextAlign.center,
              style: FonteBloco.hq.estilo(tamanho: 46 * k, cor: _branco, altura: 1).copyWith(letterSpacing: 1, shadows: const [Shadow(color: Color(0xFF8A53FF), offset: Offset(3, 3))]),
            ),
          ),
        ),
      ),
      Positioned(
        right: 10,
        bottom: 110,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          lateral(IconeDesenhado(curtido ? TipoDeIcone.coracaoCheio : TipoDeIcone.coracao, cor: curtido ? const Color(0xFFFF4D6D) : _branco, tamanho: 24), lerTexto(v['likes']), aoTocar: aoCurtir, semantica: 'Curtir, ${lerTexto(v['likes']) ?? ''}'),
          const SizedBox(height: 14),
          lateral(const IconeDesenhado(TipoDeIcone.comentario, tamanho: 24), lerTexto(v['coments']), semantica: 'Comentários, ${lerTexto(v['coments']) ?? ''}'),
          const SizedBox(height: 14),
          lateral(const IconeDesenhado(TipoDeIcone.enviar, tamanho: 24), 'Enviar'),
          const SizedBox(height: 14),
          lateral(const IconeDesenhado(TipoDeIcone.mais, tamanho: 24), null, semantica: 'Mais'),
          const SizedBox(height: 14),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _branco, width: 2)),
            child: ClipOval(child: AvatarDePessoa(quem, tamanho: 40)),
          ),
        ]),
      ),
      Positioned(
        left: 14,
        right: 70,
        bottom: 84,
        child: DefaultTextStyle.merge(
          style: TextStyle(shadows: sombra),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(pessoaDe(quem).usuario, style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 4),
            TextoRico(lerTexto(v['legenda']) ?? ''),
          ]),
        ),
      ),
      if (!ultimo)
        Positioned(
          left: 0,
          right: 0,
          bottom: 14,
          child: Opacity(
            opacity: .7,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              const IconeDesenhado(TipoDeIcone.chevCima, tamanho: 20),
              Text('deslize', style: FonteBloco.rede.estilo(tamanho: 11 * k, cor: _branco)),
            ]),
          ),
        ),
      Positioned(
        left: 0,
        right: 0,
        bottom: 70,
        height: 3,
        child: ColoredBox(
          color: const Color(0x4DFFFFFF),
          child: AnimatedBuilder(
            animation: barra,
            builder: (context, _) => FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: math.max(.02, barra.value), child: const ColoredBox(color: _branco)),
          ),
        ),
      ),
    ]);
  }
}

// -------------------------------------------------------------- stories

/// Stories: barras de progresso, toque nas laterais e enquete no fim.
class DefStories extends DefinicaoDePagina {
  const DefStories();

  @override
  String get tipo => 'stories';
  @override
  String get nome => 'Stories';
  @override
  String get subtitulo => 'telas que passam sozinhas';
  @override
  String get descricao => 'Slides de tela cheia com barras de progresso (5 s cada). Toque à direita avança, à esquerda volta. Pode ter adesivo e enquete com resultado.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('quem', TipoDeCampo.texto, nota: 'personagem que postou'),
        ParametroDeBloco('quando', TipoDeCampo.texto, padrao: '3 h'),
        ParametroDeBloco('slides', TipoDeCampo.lista, obrigatorio: true, nota: '{fundo (css), pose|svg, titulo, texto, adesivo?, enquete?}[]'),
        ParametroDeBloco('enquete', TipoDeCampo.objeto, nota: 'dentro de um slide: {pergunta, opcoes, resultados, correta?, depois}'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => PaginaDeStories(pagina: pagina, contexto: contexto);
}

class PaginaDeStories extends StatefulWidget {
  const PaginaDeStories({super.key, required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  State<PaginaDeStories> createState() => _StoriesState();
}

class _StoriesState extends State<PaginaDeStories> with SingleTickerProviderStateMixin implements PassosDaPagina {
  static const _duracao = Duration(seconds: 5);

  late final List<Map<String, Object?>> _slides = [for (final s in lerLista(widget.pagina.dados['slides'])) lerMapa(s)];
  late final AnimationController _tempo = AnimationController(vsync: this, duration: _duracao)..addStatusListener(_status);
  int _i = 0;
  bool _iniciado = false, _reduzir = false, _avisou = false;
  bool _parado = false;
  final _votos = <int, int>{};

  @override
  bool get temMais => _i < _slides.length - 1;
  @override
  bool get temAnterior => _i > 0;
  @override
  String? get rotuloDoAvancar => null;

  @override
  void initState() {
    super.initState();
    widget.contexto.controlador?.ligar(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;
    _reduzir = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _comecar();
  }

  @override
  void didUpdateWidget(PaginaDeStories old) {
    super.didUpdateWidget(old);
    if (old.contexto.controlador != widget.contexto.controlador) {
      old.contexto.controlador?.soltar(this);
      widget.contexto.controlador?.ligar(this);
    }
  }

  @override
  void dispose() {
    widget.contexto.controlador?.soltar(this);
    _tempo.dispose();
    super.dispose();
  }

  void _comecar() {
    _parado = false;
    if (_reduzir) {
      _tempo.value = 1;
    } else {
      _tempo.forward(from: 0);
    }
    if (!temMais && !_avisou) {
      _avisou = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.contexto.aoMostrarTudo?.call();
      });
    }
  }

  void _status(AnimationStatus s) {
    if (s == AnimationStatus.completed && !_parado && !_reduzir && temMais && mounted) _ir(_i + 1);
  }

  void _ir(int novo) {
    novo = novo.clamp(0, math.max(0, _slides.length - 1));
    if (novo == _i) return;
    final a = AmbienteDaLicao.maybeDe(context);
    setState(() => _i = novo);
    a?.sons?.tocar(Efeito.adicionar);
    a?.estado.emitir(EventoDaLicao(widget.pagina.id, 'story', valores: {'indice': _i}));
    widget.contexto.controlador?.avisar();
    _comecar();
  }

  @override
  bool proximo() {
    if (!temMais) return false;
    _ir(_i + 1);
    return true;
  }

  @override
  bool anterior() {
    if (!temAnterior) return false;
    _ir(_i - 1);
    return true;
  }

  @override
  void mostrarTudo() => _ir(_slides.length - 1);

  void _votar(int slide, int opcao) {
    if (_votos.containsKey(slide)) return;
    final a = AmbienteDaLicao.maybeDe(context);
    setState(() {
      _votos[slide] = opcao;
      _parado = true;
    });
    final correta = lerInteiro(lerMapa(_slides[slide]['enquete'])['correta']);
    a?.estado.emitir(EventoDaLicao(widget.pagina.id, 'enquete', valores: {'opcao': opcao, if (correta != null) 'acertou': opcao == correta}));
    if (correta != null) a?.sons?.tocar(opcao == correta ? Efeito.acerto : Efeito.erro);
  }

  @override
  Widget build(BuildContext context) {
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final quem = lerTexto(widget.pagina.dados['quem']);
    final quando = lerTexto(widget.pagina.dados['quando']) ?? '3 h';
    return TemaBlocos.trocar(
      context,
      cores: CoresBlocos.escuroPadrao,
      child: LayoutBuilder(builder: (context, caixa) {
        final alto = caixa.maxHeight.isFinite ? caixa.maxHeight : 640.0;
        return SizedBox(
          height: alto,
          child: DefaultTextStyle(
            style: FonteBloco.rede.estilo(tamanho: 16 * k, cor: _branco, altura: 1.4),
            child: LayoutBuilder(builder: (context, c) {
              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapUp: (d) {
                  if (d.localPosition.dx < c.maxWidth / 3) {
                    anterior();
                  } else {
                    proximo();
                  }
                },
                child: Stack(fit: StackFit.expand, children: [
                  if (_slides.isNotEmpty) _slide(context, _i, k),
                  Positioned(
                    top: 12,
                    left: 10,
                    right: 10,
                    child: Row(children: [
                      for (var j = 0; j < _slides.length; j++)
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(left: j == 0 ? 0 : 4),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(2),
                              child: SizedBox(
                                height: 3,
                                child: ColoredBox(
                                  color: const Color(0x59FFFFFF),
                                  child: j == _i
                                      ? AnimatedBuilder(animation: _tempo, builder: (context, _) => FractionallySizedBox(alignment: Alignment.centerLeft, widthFactor: _tempo.value, child: const ColoredBox(color: _branco)))
                                      : (j < _i ? const ColoredBox(color: _branco) : null),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ]),
                  ),
                  Positioned(
                    top: 24,
                    left: 12,
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      AvatarDePessoa(quem, tamanho: 32),
                      const SizedBox(width: 8),
                      Text(pessoaDe(quem).usuario, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                      const SizedBox(width: 6),
                      Opacity(opacity: .7, child: Text(quando, style: const TextStyle(fontSize: 14))),
                    ]),
                  ),
                ]),
              );
            }),
          ),
        );
      }),
    );
  }

  Widget _slide(BuildContext context, int i, double k) {
    final s = _slides[i];
    final fundo = gradienteCss(lerTexto(s['fundo']), reserva: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF3B1F8C), _fundoEscuro]));
    final c = TemaBlocos.coresDe(context);
    final pose = lerTexto(s['pose']);
    final svg = s['svg'];
    final titulo = lerTexto(s['titulo']) ?? '';
    final texto = lerTexto(s['texto']) ?? '';
    final adesivo = lerTexto(s['adesivo']);
    final enquete = s['enquete'] is Map ? lerMapa(s['enquete']) : null;

    return KeyedSubtree(
      key: ValueKey('slide-$i'),
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: fundo),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 70, 24, 80),
          child: Center(
            child: SingleChildScrollView(
              physics: const NeverScrollableScrollPhysics(),
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [
                if (pose != null)
                  ConstrainedBox(constraints: const BoxConstraints(maxHeight: 250, maxWidth: 220), child: FittedBox(fit: BoxFit.scaleDown, child: figuraDaPose(context, pose, quem: lerTexto(widget.pagina.dados['quem']), largura: 200)))
                else if (svg != null)
                  ConstrainedBox(constraints: const BoxConstraints(maxHeight: 230, maxWidth: 230), child: imagemOuIlustracao(context, svg, alt: titulo)),
                if (titulo.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 10),
                    child: DefaultTextStyle.merge(
                      style: FonteBloco.titulo.estilo(tamanho: 30 * k, cor: _branco, peso: FontWeight.w700, altura: 1.1),
                      textAlign: TextAlign.center,
                      child: TextoRico(titulo, alinhar: TextAlign.center),
                    ),
                  ),
                if (texto.isNotEmpty) TextoRico(texto, alinhar: TextAlign.center),
                if (adesivo != null && adesivo.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Transform.rotate(
                      angle: -3 * math.pi / 180,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(color: _branco, borderRadius: BorderRadius.circular(10)),
                        child: Text(adesivo, style: FonteBloco.rede.estilo(tamanho: 16 * k, cor: const Color(0xFF222222), peso: FontWeight.w800)),
                      ),
                    ),
                  ),
                if (enquete != null) Padding(padding: const EdgeInsets.only(top: 12), child: _Enquete(slide: i, dados: enquete, voto: _votos[i], aoVotar: (o) => _votar(i, o), k: k, cores: c)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

class _Enquete extends StatelessWidget {
  const _Enquete({required this.slide, required this.dados, required this.voto, required this.aoVotar, required this.k, required this.cores});
  final int slide;
  final Map<String, Object?> dados;
  final int? voto;
  final void Function(int) aoVotar;
  final double k;
  final CoresBlocos cores;

  @override
  Widget build(BuildContext context) {
    final opcoes = [for (final o in lerLista(dados['opcoes'])) lerTexto(o) ?? ''];
    final resultados = [for (final r in lerLista(dados['resultados'])) lerInteiro(r) ?? 0];
    final correta = lerInteiro(dados['correta']);
    final votou = voto != null;
    const tinta = Color(0xFF222222);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: _branco, borderRadius: BorderRadius.circular(16)),
      child: DefaultTextStyle(
        style: FonteBloco.rede.estilo(tamanho: 15 * k, cor: tinta, altura: 1.35),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          DefaultTextStyle.merge(style: const TextStyle(fontWeight: FontWeight.w700), child: TextoRico(lerTexto(dados['pergunta']) ?? '', alinhar: TextAlign.center)),
          for (var j = 0; j < opcoes.length; j++)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Semantics(
                button: !votou,
                label: votou ? '${opcoes[j]}, ${j < resultados.length ? resultados[j] : 0}%' : opcoes[j],
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: votou ? null : () => aoVotar(j),
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: votou && j == correta ? const Color(0xFFC6F6D5) : (votou && j == voto ? const Color(0xFFE6E0F5) : const Color(0xFFF1EEF8)),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: votou && j == voto ? const Color(0xFF8A53FF) : const Color(0x1F000000), width: votou && j == voto ? 2 : 1),
                    ),
                    child: Text(
                      votou ? '${opcoes[j]} · ${j < resultados.length ? resultados[j] : 0}%' : opcoes[j],
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ),
          if (votou && (lerTexto(dados['depois']) ?? '').isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: DefaultTextStyle.merge(style: TextStyle(fontSize: 13.5 * k), child: TextoRico(lerTexto(dados['depois']), alinhar: TextAlign.center)),
            ),
        ]),
      ),
    );
  }
}
