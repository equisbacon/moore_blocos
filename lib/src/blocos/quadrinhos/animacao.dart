import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../comum/arquivos.dart';
import '../../comum/icones.dart';
import '../../comum/moldura.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';
import '../midia/imagem.dart';
import 'poses.dart';

class DefAnimacao extends DefinicaoDeBloco {
  const DefAnimacao();
  @override
  String get tipo => 'animacao';
  @override
  String get nome => 'Animação quadro a quadro';
  @override
  String get grupo => 'Quadrinhos e personagens';
  @override
  String get descricao => 'Sequência de imagens em loop, estilo GIF, com pausa ao toque. Cada quadro é um id de imagem ou uma pose de corpo inteiro (hq:moore:feliz). Lottie ainda não é desenhado: aparece o aviso.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('quadros', TipoDeCampo.lista, nota: 'ids de imagem em ordem'),
        ParametroDeBloco('ms', TipoDeCampo.numero, padrao: 700, nota: 'tempo de cada quadro'),
        ParametroDeBloco('lottie', TipoDeCampo.asset, nota: 'alternativa aos quadros (ainda não suportado)'),
        ParametroDeBloco('legenda', TipoDeCampo.textoRico),
        ParametroDeBloco('descricao', TipoDeCampo.texto, nota: 'lida por leitor de tela'),
        ParametroDeBloco('largura', TipoDeCampo.medida, padrao: '100%'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => Animacao(
        quadros: [for (final q in lerLista(b['quadros'])) '$q'],
        ms: (lerNumero(b['ms']) ?? 700).round().clamp(80, 10000),
        lottie: lerTexto(b['lottie']),
        legenda: lerTexto(b['legenda']),
        descricao: lerTexto(b['descricao']),
        largura: Medida.ler(b['largura']),
        semente: sementeDe(b.id),
      );
}

class Animacao extends StatefulWidget {
  const Animacao({super.key, required this.quadros, this.ms = 700, this.lottie, this.legenda, this.descricao, this.largura, this.semente = 1});
  final List<String> quadros;
  final int ms;
  final String? lottie, legenda, descricao;
  final Medida? largura;
  final int semente;

  @override
  State<Animacao> createState() => _AnimacaoState();
}

class _AnimacaoState extends State<Animacao> {
  Timer? _t;
  int _i = 0;
  bool _toca = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduz = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduz && _toca && _t == null && widget.quadros.length > 1 && _primeira) _toca = false;
    _primeira = false;
    _agendar();
  }

  bool _primeira = true;

  void _agendar() {
    _t?.cancel();
    _t = null;
    if (_toca && widget.quadros.length > 1 && TickerMode.valuesOf(context).enabled) {
      _t = Timer.periodic(Duration(milliseconds: widget.ms), (_) => setState(() => _i = (_i + 1) % widget.quadros.length));
    }
  }

  /// `hq:c_happy` (chave de corpo inteiro) ou `hq:moore:feliz` (quem e pose).
  String? _poseDe(String id) {
    if (!id.startsWith('hq:')) return null;
    final r = id.substring(3);
    if (r.contains(':')) {
      final i = r.indexOf(':');
      return chaveDaPose(r.substring(0, i), r.substring(i + 1));
    }
    return posesHQ.containsKey(r) ? r : null;
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    Widget miolo;
    if (widget.quadros.isEmpty) {
      miolo = ImagemReservada(nome: widget.lottie != null ? 'lottie: ${widget.lottie}' : 'animação', proporcao: 4 / 3);
    } else {
      final id = widget.quadros[_i % widget.quadros.length];
      final pose = _poseDe(id);
      final img = pose == null ? imagemDe(context, id) : null;
      miolo = pose != null
          ? FittedBox(fit: BoxFit.contain, child: PoseNaMoldura(chave: pose, largura: 260))
          : img == null
              ? ImagemReservada(nome: id, proporcao: 4 / 3)
              : Image(image: img, fit: BoxFit.contain, gaplessPlayback: true, errorBuilder: (_, e, s) => ImagemReservada(nome: id, proporcao: 4 / 3));
    }
    final total = widget.quadros.length;
    final tela = Semantics(
      button: total > 1,
      label: widget.descricao ?? 'Animação',
      hint: total > 1 ? (_toca ? 'Toque para pausar' : 'Toque para tocar') : null,
      child: GestureDetector(
        onTap: total < 2
            ? null
            : () {
                setState(() => _toca = !_toca);
                _agendar();
              },
        child: Moldura(
          fundo: c.cartao,
          borda: c.linha,
          raio: 14,
          semente: widget.semente,
          padding: const EdgeInsets.all(8),
          child: Stack(alignment: Alignment.bottomRight, children: [
            Center(child: miolo),
            if (total > 1)
              Padding(
                padding: const EdgeInsets.all(2),
                child: IconeDesenhado(_toca ? TipoDeIcone.pausa : TipoDeIcone.play, cor: c.suave, tamanho: corpo * .9),
              ),
          ]),
        ),
      ),
    );
    return Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
      LayoutBuilder(builder: (context, caixa) {
        final w = widget.largura?.emPx(caixa.maxWidth) ?? caixa.maxWidth;
        return SizedBox(width: w.clamp(0, caixa.maxWidth), child: tela);
      }),
      if (widget.legenda != null && widget.legenda!.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 6),
          child: TextoRico(widget.legenda, alinhar: TextAlign.center, estilo: FonteBloco.mao.estilo(tamanho: corpo * .85, cor: c.suave)),
        ),
    ]);
  }
}
