import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/icones.dart';
import '../../comum/ilustracoes.dart';
import '../../comum/reprodutor.dart';
import '../../licao/ambiente.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/cores_blocos.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class LegendaDeVideo {
  const LegendaDeVideo(this.em, this.texto);
  final double em;
  final String texto;
}

class PausaDeVideo {
  const PausaDeVideo({required this.em, required this.pergunta, required this.opcoes, required this.correta, this.seAcertar, this.seErrar});
  final double em;
  final String pergunta;
  final List<String> opcoes;
  final int correta;
  final String? seAcertar, seErrar;

  factory PausaDeVideo.deJson(Map<String, Object?> m) => PausaDeVideo(
        em: lerNumero(m['em']) ?? 0,
        pergunta: lerTexto(m['pergunta']) ?? '',
        opcoes: [for (final o in lerLista(m['opcoes'])) lerTexto(o) ?? ''],
        correta: lerInteiro(m['correta']) ?? 0,
        seAcertar: lerTexto(m['seAcertar']),
        seErrar: lerTexto(m['seErrar']),
      );
}

class DefVideo extends DefinicaoDeBloco {
  const DefVideo();
  @override
  String get tipo => 'video';
  @override
  String get nome => 'Vídeo';
  @override
  String get grupo => 'Mídia';
  @override
  String get descricao => 'Vídeo com legendas e pausas com pergunta. Sem arquivo de vídeo, o bloco simula a linha do tempo sobre a capa.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('arquivo', TipoDeCampo.asset, nota: 'vídeo real (o pacote ainda simula a linha do tempo sobre a capa)'),
        ParametroDeBloco('url', TipoDeCampo.asset),
        ParametroDeBloco('capa', TipoDeCampo.qualquer, nota: 'asset ou ilustração'),
        ParametroDeBloco('duracao', TipoDeCampo.numero, nota: 'segundos'),
        ParametroDeBloco('legendas', TipoDeCampo.lista, nota: '{em, texto}[]'),
        ParametroDeBloco('pausas', TipoDeCampo.lista, nota: '{em, pergunta, opcoes, correta, seAcertar, seErrar}[]'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => VideoSimulado(
        capa: b['capa'] ?? 'sky',
        duracao: lerNumero(b['duracao']) ?? 20,
        legendas: [for (final l in lerLista(b['legendas'])) LegendaDeVideo(lerNumero(lerMapa(l)['em']) ?? 0, lerTexto(lerMapa(l)['texto']) ?? '')],
        pausas: [for (final p in lerLista(b['pausas'])) PausaDeVideo.deJson(lerMapa(p))]..sort((a, b) => a.em.compareTo(b.em)),
      );
}

class VideoSimulado extends StatefulWidget {
  const VideoSimulado({super.key, required this.capa, required this.duracao, this.legendas = const [], this.pausas = const [], this.semente = 1});
  final Object? capa;
  final double duracao;
  final List<LegendaDeVideo> legendas;
  final List<PausaDeVideo> pausas;
  final int semente;

  @override
  State<VideoSimulado> createState() => _VideoSimuladoState();
}

class _VideoSimuladoState extends State<VideoSimulado> {
  late final ReprodutorSimulado _r = ReprodutorSimulado(duracao: widget.duracao, aoAvancar: _checar)..addListener(() => setState(() {}));
  final _respondidas = <int>{};
  int? _pausaAtiva;
  int? _escolha;

  bool _checar(double t) {
    for (var i = 0; i < widget.pausas.length; i++) {
      if (!_respondidas.contains(i) && t >= widget.pausas[i].em) {
        _pausaAtiva = i;
        _escolha = null;
        return true;
      }
    }
    return false;
  }

  @override
  void dispose() {
    _r.dispose();
    super.dispose();
  }

  void _escolher(int o) {
    final p = widget.pausas[_pausaAtiva!];
    final ok = o == p.correta;
    AmbienteDaLicao.tocar(context, ok ? Efeito.acerto : Efeito.erro);
    setState(() => _escolha = o);
  }

  void _continuar() {
    setState(() {
      _respondidas.add(_pausaAtiva!);
      _pausaAtiva = null;
      _escolha = null;
    });
    _r.tocar();
  }

  void _buscar(double t) {
    // Perguntas antes do ponto escolhido contam como vistas; as de depois reabrem.
    _respondidas
      ..clear()
      ..addAll([for (var i = 0; i < widget.pausas.length; i++) if (widget.pausas[i].em <= t) i]);
    _pausaAtiva = null;
    _r.buscar(t);
  }

  String? get _legenda {
    String? atual;
    for (final l in widget.legendas) {
      if (l.em <= _r.t) atual = l.texto;
    }
    return atual;
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final ativa = _pausaAtiva == null ? null : widget.pausas[_pausaAtiva!];
    final legenda = _legenda;
    final noInicio = _r.t == 0 && !_r.tocando;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      DecoratedBox(
        decoration: BoxDecoration(color: const Color(0xFF14131B), borderRadius: BorderRadius.circular(12), border: Border.all(color: c.tinta, width: 2)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Stack(fit: StackFit.expand, children: [
              FittedBox(fit: BoxFit.cover, clipBehavior: Clip.hardEdge, child: SizedBox(width: 400, height: 240, child: imagemOuIlustracao(context, widget.capa, fit: BoxFit.cover))),
              if (ativa == null)
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _r.alternar,
                  child: Center(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 160),
                      opacity: _r.tocando ? 0 : 1,
                      child: Container(
                        width: 62,
                        height: 62,
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xCC000000)),
                        alignment: Alignment.center,
                        child: IconeDesenhado(_r.terminou ? TipoDeIcone.repetir : TipoDeIcone.play, tamanho: 30),
                      ),
                    ),
                  ),
                ),
              if (legenda != null && ativa == null && !noInicio)
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 8,
                  child: Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: const Color(0xCC000000), borderRadius: BorderRadius.circular(6)),
                      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), child: Text(legenda, textAlign: TextAlign.center, style: FonteBloco.leitura.estilo(tamanho: corpo * .8, cor: const Color(0xFFFFFFFF)))),
                    ),
                  ),
                ),
              if (ativa != null) Positioned.fill(child: _pergunta(ativa, c, corpo)),
            ]),
          ),
        ),
      ),
      const SizedBox(height: 8),
      Row(children: [
        GestureDetector(
          onTap: ativa != null ? null : _r.alternar,
          child: Semantics(
            button: true,
            label: _r.tocando ? 'Pausar' : 'Tocar',
            child: SizedBox(width: 34, height: 30, child: Center(child: IconeDesenhado(_r.tocando ? TipoDeIcone.pausa : TipoDeIcone.play, cor: c.roxoTexto, tamanho: 20))),
          ),
        ),
        Expanded(child: _Progresso(r: _r, marcas: [for (final p in widget.pausas) p.em], aoBuscar: _buscar)),
        const SizedBox(width: 8),
        Text('${formatarTempo(_r.t)} / ${formatarTempo(widget.duracao)}', style: FonteBloco.leitura.estilo(tamanho: corpo * .78, cor: c.suave)),
      ]),
    ]);
  }

  Widget _pergunta(PausaDeVideo p, CoresBlocos c, double corpo) {
    final respondeu = _escolha != null;
    final ok = respondeu && _escolha == p.correta;
    return DecoratedBox(
        decoration: BoxDecoration(color: c.cartao.withValues(alpha: .96)),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: SingleChildScrollView(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              Text(p.pergunta, textAlign: TextAlign.center, style: FonteBloco.titulo.estilo(tamanho: corpo * .95, cor: c.tinta, peso: FontWeight.w700)),
              const SizedBox(height: 6),
              Wrap(alignment: WrapAlignment.center, spacing: 8, runSpacing: 6, children: [
                for (var i = 0; i < p.opcoes.length; i++)
                  GestureDetector(
                    onTap: respondeu ? null : () => _escolher(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: respondeu ? (i == p.correta ? c.ok : (i == _escolha ? c.ruim : c.cartao)) : c.cartao,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: respondeu && i == p.correta ? c.okBorda : (respondeu && i == _escolha ? c.vermelho : c.roxo), width: 2),
                      ),
                      child: Text(p.opcoes[i], style: FonteBloco.titulo.estilo(tamanho: corpo * .86, cor: c.tinta, peso: FontWeight.w700)),
                    ),
                  ),
              ]),
              if (respondeu) ...[
                const SizedBox(height: 6),
                TextoRico(ok ? (p.seAcertar ?? 'Isso!') : (p.seErrar ?? 'Ainda não.'), alinhar: TextAlign.center, estilo: FonteBloco.leitura.estilo(tamanho: corpo * .8, cor: c.tinta)),
                const SizedBox(height: 4),
                Center(
                  child: GestureDetector(
                    onTap: _continuar,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
                      decoration: BoxDecoration(color: c.roxo, borderRadius: BorderRadius.circular(16)),
                      child: Text('Continuar', style: FonteBloco.titulo.estilo(tamanho: corpo * .82, cor: const Color(0xFFFFFFFF), peso: FontWeight.w700)),
                    ),
                  ),
                ),
              ],
            ]),
          ),
        ),
    );
  }
}

class _Progresso extends StatelessWidget {
  const _Progresso({required this.r, required this.marcas, required this.aoBuscar});
  final ReprodutorSimulado r;
  final List<double> marcas;
  final ValueChanged<double> aoBuscar;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    return LayoutBuilder(builder: (context, caixa) {
      final w = caixa.maxWidth;
      double tempoEm(double dx) => (dx / w).clamp(0, 1) * r.duracao;
      final f = r.duracao == 0 ? 0.0 : r.t / r.duracao;
      return Semantics(
        slider: true,
        label: 'Progresso do vídeo',
        value: formatarTempo(r.t),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => aoBuscar(tempoEm(d.localPosition.dx)),
          onHorizontalDragUpdate: (d) => aoBuscar(tempoEm(d.localPosition.dx)),
          child: SizedBox(
            height: 28,
            child: Stack(alignment: Alignment.centerLeft, children: [
              Container(height: 6, decoration: BoxDecoration(color: c.linha, borderRadius: BorderRadius.circular(3))),
              Container(height: 6, width: w * f, decoration: BoxDecoration(color: c.roxo, borderRadius: BorderRadius.circular(3))),
              for (final m in marcas) Positioned(left: (r.duracao == 0 ? 0 : m / r.duracao) * w - 2, child: Container(width: 4, height: 12, decoration: BoxDecoration(color: c.amarelo, borderRadius: BorderRadius.circular(2)))),
              Positioned(left: math.max(0, w * f - 7), child: Container(width: 14, height: 14, decoration: BoxDecoration(shape: BoxShape.circle, color: c.roxo, border: Border.all(color: const Color(0xFFFFFFFF), width: 2)))),
            ]),
          ),
        ),
      );
    });
  }
}
