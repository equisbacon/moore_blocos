import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../blocos/redes/pessoas.dart';
import '../comum/icones.dart';
import '../comum/reprodutor.dart';
import '../licao/ambiente.dart';
import '../licao/estado.dart';
import '../modelo/licao.dart';
import '../modelo/valores.dart';
import '../registro/definicao.dart';
import '../tema/cores_blocos.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';
import '../texto/texto_rico.dart';
import 'comum.dart';
import 'definicao.dart';

const _amarelo = Color(0xFFF1C24A);
const _roxoClaro = Color(0xFFB9AEDB);
const _roxoEscuro = Color(0xFF2B1B4F);

/// Player de podcast com capa, onda, ±15 s e transcrição que acompanha.
class DefPodcast extends DefinicaoDePagina {
  const DefPodcast();

  @override
  String get tipo => 'podcast';
  @override
  String get nome => 'Podcast';
  @override
  String get subtitulo => 'player com transcrição';
  @override
  String get descricao => 'Capa com o nome do programa, botão de tocar, onda para buscar no tempo, voltar e avançar 15 s e a transcrição com a fala atual em destaque.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('programa', TipoDeCampo.texto, obrigatorio: true),
        ParametroDeBloco('titulo', TipoDeCampo.textoRico, obrigatorio: true),
        ParametroDeBloco('episodio', TipoDeCampo.texto),
        ParametroDeBloco('apresentam', TipoDeCampo.texto),
        ParametroDeBloco('arquivo', TipoDeCampo.asset, nota: 'áudio real (o pacote simula o tempo)'),
        ParametroDeBloco('duracao', TipoDeCampo.numero, nota: 'segundos'),
        ParametroDeBloco('transcricao', TipoDeCampo.lista, nota: '{em, quem, texto}[]'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => PaginaDePodcast(pagina: pagina, contexto: contexto);
}

class FalaDoPodcast {
  const FalaDoPodcast(this.em, this.quem, this.texto);
  final double em;
  final String? quem;
  final String texto;
}

class PaginaDePodcast extends StatefulWidget {
  const PaginaDePodcast({super.key, required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  State<PaginaDePodcast> createState() => _PodcastState();
}

class _PodcastState extends State<PaginaDePodcast> {
  late final List<FalaDoPodcast> _falas = [
    for (final l in lerLista(widget.pagina.dados['transcricao']))
      FalaDoPodcast(lerNumero(lerMapa(l)['em']) ?? 0, lerTexto(lerMapa(l)['quem']), lerTexto(lerMapa(l)['texto']) ?? ''),
  ];
  late final double _duracao = lerNumero(widget.pagina.dados['duracao']) ?? (_falas.isEmpty ? 60 : _falas.last.em + 10);
  late final ReprodutorSimulado _r = ReprodutorSimulado(duracao: _duracao)..addListener(_mudou);
  bool _avisou = false;

  void _mudou() {
    if (!mounted) return;
    setState(() {});
    if (!_avisou && _r.terminou) {
      _avisou = true;
      AmbienteDaLicao.maybeDe(context)?.estado.emitir(EventoDaLicao(widget.pagina.id, 'terminou'));
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.contexto.aoMostrarTudo?.call();
    });
  }

  @override
  void dispose() {
    _r.dispose();
    super.dispose();
  }

  int get _atual {
    var a = -1;
    for (var i = 0; i < _falas.length; i++) {
      if (_falas[i].em <= _r.t) a = i;
    }
    return a;
  }

  void _pular(double s) => _r.buscar(_r.t + s);

  @override
  Widget build(BuildContext context) {
    final d = widget.pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final base = FonteBloco.rede.estilo(tamanho: 15 * k, cor: const Color(0xFFFFFFFF), altura: 1.5);
    final programa = lerTexto(d['programa']) ?? '';
    final sub = [lerTexto(d['episodio']), lerTexto(d['apresentam'])].where((e) => e != null && e.isNotEmpty).join(' · ');
    final atual = _atual;

    final capa = Center(
      child: Container(
        width: 210,
        height: 210,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF8A53FF), _amarelo]),
          boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 30, offset: Offset(0, 14))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(children: [
          Positioned(right: -16, bottom: -24, width: 120, child: figuraDaPose(context, 'mooSent', largura: 120)),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(
                programa,
                textAlign: TextAlign.center,
                style: FonteBloco.hq.estilo(tamanho: 34, cor: const Color(0xFFFFFFFF), altura: 1).copyWith(
                  letterSpacing: 1,
                  shadows: const [Shadow(color: _roxoEscuro, offset: Offset(2, 2))],
                ),
              ),
            ),
          ),
        ]),
      ),
    );

    final cabeca = Row(children: [
      Semantics(
        button: true,
        label: _r.tocando ? 'Pausar' : 'Tocar',
        child: GestureDetector(
          onTap: _r.alternar,
          child: Container(
            width: 60,
            height: 60,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: _amarelo, shape: BoxShape.circle),
            child: IconeDesenhado(_r.tocando ? TipoDeIcone.pausa : (_r.terminou ? TipoDeIcone.repetir : TipoDeIcone.play), cor: _roxoEscuro, tamanho: 28),
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          DefaultTextStyle.merge(
            style: FonteBloco.rede.estilo(tamanho: 19 * k, cor: const Color(0xFFFFFFFF), peso: FontWeight.w800, altura: 1.2),
            child: TextoRico(lerTexto(d['titulo']) ?? ''),
          ),
          if (sub.isNotEmpty) Text(sub, style: FonteBloco.rede.estilo(tamanho: 14 * k, cor: _roxoClaro, altura: 1.3)),
        ]),
      ),
    ]);

    final onda = _Onda(progresso: _duracao <= 0 ? 0 : _r.t / _duracao, aoBuscar: (f) => _r.buscar(f * _duracao));

    Widget botao(Widget icone, String rotulo, VoidCallback aoTocar) => Semantics(
          button: true,
          label: rotulo,
          excludeSemantics: true,
          child: GestureDetector(
            onTap: aoTocar,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0x1AFFFFFF)),
              child: icone,
            ),
          ),
        );

    final controles = Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      botao(
        Row(mainAxisSize: MainAxisSize.min, children: [
          const IconeDesenhado(TipoDeIcone.repetir, tamanho: 18),
          const SizedBox(width: 2),
          Text('15', style: FonteBloco.rede.estilo(tamanho: 13, cor: const Color(0xFFFFFFFF), peso: FontWeight.w700)),
        ]),
        'Voltar 15 segundos',
        () => _pular(-15),
      ),
      const SizedBox(width: 40),
      botao(
        Row(mainAxisSize: MainAxisSize.min, children: [
          Text('15', style: FonteBloco.rede.estilo(tamanho: 13, cor: const Color(0xFFFFFFFF), peso: FontWeight.w700)),
          const SizedBox(width: 2),
          Transform.scale(scaleX: -1, child: const IconeDesenhado(TipoDeIcone.repetir, tamanho: 18)),
        ]),
        'Avançar 15 segundos',
        () => _pular(15),
      ),
    ]);

    final transcricao = Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      decoration: BoxDecoration(color: const Color(0x12FFFFFF), borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        for (var i = 0; i < _falas.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 300),
              opacity: i == atual ? 1 : .45,
              child: Semantics(
                container: true,
                label: '${pessoaDe(_falas[i].quem).nome}: ${textoPuroSimples(_falas[i].texto)}',
                child: ExcludeSemantics(
                  child: DefaultTextStyle.merge(
                    style: const TextStyle(),
                    child: TextoRico('<b><span data-cor="#F1C24A">${pessoaDe(_falas[i].quem).nome}:</span></b> ${_falas[i].texto}'),
                  ),
                ),
              ),
            ),
          ),
      ]),
    );

    return TemaBlocos.trocar(
      context,
      cores: CoresBlocos.escuroPadrao,
      child: PaginaSimples(
        contexto: widget.contexto,
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 48),
        fundo: (f) => DecoratedBox(
          decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [_roxoEscuro, Color(0xFF120C22)])),
          child: f,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: DefaultTextStyle(
              style: base,
              child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                capa,
                const SizedBox(height: 18),
                cabeca,
                const SizedBox(height: 6),
                onda,
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(formatarTempo(_r.t), style: FonteBloco.rede.estilo(tamanho: 12, cor: _roxoClaro)),
                  Text(formatarTempo(_duracao), style: FonteBloco.rede.estilo(tamanho: 12, cor: _roxoClaro)),
                ]),
                const SizedBox(height: 10),
                controles,
                const SizedBox(height: 18),
                transcricao,
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Texto sem marcação, para o rótulo de acessibilidade.
String textoPuroSimples(String t) => t.replaceAll(RegExp(r'<[^>]*>'), '');

/// Onda de 56 barras; toque ou arrasto busca no tempo.
class _Onda extends StatelessWidget {
  const _Onda({required this.progresso, required this.aoBuscar});
  final double progresso;
  final void Function(double fracao) aoBuscar;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, k) {
        void ir(double dx) => aoBuscar((dx / k.maxWidth).clamp(0.0, 1.0));
        return Semantics(
          slider: true,
          label: 'Posição do episódio',
          value: '${(progresso * 100).round()}%',
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (d) => ir(d.localPosition.dx),
            onHorizontalDragUpdate: (d) => ir(d.localPosition.dx),
            child: SizedBox(height: 62, width: double.infinity, child: CustomPaint(painter: _PintorDaOnda(progresso))),
          ),
        );
      });
}

class _PintorDaOnda extends CustomPainter {
  _PintorDaOnda(this.progresso);
  final double progresso;

  static const _n = 56;

  @override
  void paint(Canvas canvas, Size size) {
    final passo = size.width / _n;
    final largura = math.max(1.5, passo - 2);
    for (var i = 0; i < _n; i++) {
      final pct = (18 + (math.sin(i * 1.3) * 62 + math.cos(i * .4) * 18).abs()).clamp(0, 100) / 100;
      final h = size.height * .8 * pct;
      final tocada = (i + .5) / _n <= progresso;
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(i * passo + passo / 2, size.height / 2), width: largura, height: h), const Radius.circular(2));
      canvas.drawRRect(r, Paint()..color = tocada ? _amarelo : const Color(0x40FFFFFF));
    }
  }

  @override
  bool shouldRepaint(_PintorDaOnda old) => old.progresso != progresso;
}
