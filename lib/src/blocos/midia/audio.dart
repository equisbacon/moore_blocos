import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../comum/icones.dart';
import '../../comum/moldura.dart';
import '../../comum/personagens.dart';
import '../../comum/reprodutor.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class FalaDeAudio {
  const FalaDeAudio(this.em, this.quem, this.texto);
  final double em;
  final String quem, texto;
}

class DefAudio extends DefinicaoDeBloco {
  const DefAudio();
  @override
  String get tipo => 'audio';
  @override
  String get nome => 'Áudio / podcast';
  @override
  String get grupo => 'Mídia';
  @override
  String get descricao => 'Player de áudio com transcrição que acompanha o tempo. Sem arquivo de áudio, o bloco simula a linha do tempo.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('arquivo', TipoDeCampo.asset, nota: 'áudio real (o pacote ainda simula a linha do tempo)'),
        ParametroDeBloco('titulo', TipoDeCampo.texto),
        ParametroDeBloco('programa', TipoDeCampo.texto, padrao: 'Podcast'),
        ParametroDeBloco('duracao', TipoDeCampo.numero, nota: 'segundos'),
        ParametroDeBloco('transcricao', TipoDeCampo.lista, nota: '{em, quem, texto}[]'),
        ParametroDeBloco('velocidades', TipoDeCampo.bool, padrao: true),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => AudioSimulado(
        titulo: lerTexto(b['titulo']) ?? '',
        programa: lerTexto(b['programa']) ?? 'Podcast',
        duracao: lerNumero(b['duracao']) ?? 30,
        transcricao: [for (final t in lerLista(b['transcricao'])) FalaDeAudio(lerNumero(lerMapa(t)['em']) ?? 0, lerTexto(lerMapa(t)['quem']) ?? '', lerTexto(lerMapa(t)['texto']) ?? '')],
        velocidades: lerBool(b['velocidades'], true),
        semente: sementeDe(b.id),
      );
}

class AudioSimulado extends StatefulWidget {
  const AudioSimulado({super.key, required this.titulo, this.programa = 'Podcast', required this.duracao, this.transcricao = const [], this.velocidades = true, this.semente = 1});
  final String titulo, programa;
  final double duracao;
  final List<FalaDeAudio> transcricao;
  final bool velocidades;
  final int semente;

  @override
  State<AudioSimulado> createState() => _AudioSimuladoState();
}

class _AudioSimuladoState extends State<AudioSimulado> {
  late final ReprodutorSimulado _r = ReprodutorSimulado(duracao: widget.duracao)..addListener(() => setState(() {}));

  @override
  void dispose() {
    _r.dispose();
    super.dispose();
  }

  int get _falaAtual {
    var a = -1;
    for (var i = 0; i < widget.transcricao.length; i++) {
      if (widget.transcricao[i].em <= _r.t) a = i;
    }
    return a;
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final atual = _falaAtual;
    return Moldura(
      fundo: c.cartao,
      borda: c.linha,
      raio: 16,
      semente: widget.semente,
      padding: const EdgeInsets.all(12),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), gradient: LinearGradient(colors: [c.roxo, c.azul], begin: Alignment.topLeft, end: Alignment.bottomRight)),
            alignment: Alignment.center,
            child: Text(widget.programa.isEmpty ? '♪' : widget.programa.characters.first.toUpperCase(), style: FonteBloco.titulo.estilo(tamanho: corpo * 1.8, cor: const Color(0xFFFFFFFF), peso: FontWeight.w700, altura: 1)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(widget.programa, style: FonteBloco.titulo.estilo(tamanho: corpo * .74, cor: c.roxoTexto, peso: FontWeight.w700)),
              TextoRico(widget.titulo, estilo: FonteBloco.titulo.estilo(tamanho: corpo * .98, cor: c.tinta, peso: FontWeight.w700, altura: 1.2)),
            ]),
          ),
          const SizedBox(width: 8),
          Semantics(
            button: true,
            label: _r.tocando ? 'Pausar' : 'Ouvir',
            child: GestureDetector(
              onTap: _r.alternar,
              child: Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(shape: BoxShape.circle, color: c.roxo),
                alignment: Alignment.center,
                child: IconeDesenhado(_r.tocando ? TipoDeIcone.pausa : (_r.terminou ? TipoDeIcone.repetir : TipoDeIcone.play), tamanho: 26),
              ),
            ),
          ),
        ]),
        const SizedBox(height: 10),
        _Onda(r: _r, semente: widget.semente),
        const SizedBox(height: 4),
        Wrap(alignment: WrapAlignment.spaceBetween, crossAxisAlignment: WrapCrossAlignment.center, runSpacing: 4, children: [
          Text('${formatarTempo(_r.t)} / ${formatarTempo(widget.duracao)}', style: FonteBloco.leitura.estilo(tamanho: corpo * .78, cor: c.suave)),
          if (widget.velocidades)
            Row(mainAxisSize: MainAxisSize.min, children: [
              for (final v in const [1.0, 1.5, 2.0])
                Padding(
                  padding: const EdgeInsets.only(left: 6),
                  child: GestureDetector(
                    onTap: () => _r.mudarVelocidade(v),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                      decoration: BoxDecoration(color: _r.velocidade == v ? c.roxo : null, borderRadius: BorderRadius.circular(10), border: Border.all(color: c.roxo, width: 1.6)),
                      child: Text('${v == v.roundToDouble() ? v.toInt() : v}x', style: FonteBloco.titulo.estilo(tamanho: corpo * .74, cor: _r.velocidade == v ? const Color(0xFFFFFFFF) : c.roxoTexto, peso: FontWeight.w700)),
                    ),
                  ),
                ),
            ]),
        ]),
        if (widget.transcricao.isNotEmpty) ...[
          const SizedBox(height: 8),
          for (var i = 0; i < widget.transcricao.length; i++)
            GestureDetector(
              onTap: () => _r.buscar(widget.transcricao[i].em),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                margin: const EdgeInsets.only(top: 3),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: i == atual ? c.narracao : null, borderRadius: BorderRadius.circular(8)),
                child: Text.rich(TextSpan(children: [
                  if (widget.transcricao[i].quem.isNotEmpty) TextSpan(text: '${_nome(widget.transcricao[i].quem)}: ', style: FonteBloco.titulo.estilo(tamanho: corpo * .8, cor: corDoPersonagem(widget.transcricao[i].quem, c.roxoTexto), peso: FontWeight.w700)),
                  TextSpan(text: widget.transcricao[i].texto, style: FonteBloco.leitura.estilo(tamanho: corpo * .86, cor: i == atual ? c.tinta : c.suave, peso: i == atual ? FontWeight.w700 : FontWeight.w400)),
                ])),
              ),
            ),
        ],
      ]),
    );
  }

  String _nome(String q) => q.isEmpty ? q : q[0].toUpperCase() + q.substring(1);
}

class _Onda extends StatelessWidget {
  const _Onda({required this.r, required this.semente});
  final ReprodutorSimulado r;
  final int semente;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    return LayoutBuilder(builder: (context, caixa) {
      final w = caixa.maxWidth;
      return Semantics(
        slider: true,
        label: 'Posição do áudio',
        value: formatarTempo(r.t),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => r.buscar((d.localPosition.dx / w).clamp(0, 1) * r.duracao),
          onHorizontalDragUpdate: (d) => r.buscar((d.localPosition.dx / w).clamp(0, 1) * r.duracao),
          child: SizedBox(height: 40, child: CustomPaint(painter: _PintorDaOnda(r.duracao == 0 ? 0 : r.t / r.duracao, c.roxo, c.linha, semente), size: Size(w, 40))),
        ),
      );
    });
  }
}

class _PintorDaOnda extends CustomPainter {
  _PintorDaOnda(this.f, this.tocado, this.resto, this.semente);
  final double f;
  final Color tocado, resto;
  final int semente;

  @override
  void paint(Canvas canvas, Size s) {
    const n = 48;
    final largura = s.width / n;
    for (var i = 0; i < n; i++) {
      // Alturas fixas por semente: parecem uma forma de onda de fala.
      final h = 8 + 26 * (.5 + .5 * _ruido(i, semente));
      final cor = (i + .5) / n <= f ? tocado : resto;
      final r = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(largura * (i + .5), s.height / 2), width: largura * .56, height: h), const Radius.circular(2));
      canvas.drawRRect(r, Paint()..color = cor);
    }
  }

  double _ruido(int i, int s) {
    final v = math.sin(i * 12.9898 + s * 78.233) * 43758.5453;
    return (v - v.floorToDouble()) * 2 - 1;
  }

  @override
  bool shouldRepaint(_PintorDaOnda o) => o.f != f || o.tocado != tocado || o.resto != resto;
}
