import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/ilustracoes.dart';
import '../../comum/icones.dart';
import '../../comum/moldura.dart' show sementeDe;
import '../../comum/reprodutor.dart';
import '../../licao/ambiente.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/cores_blocos.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';
import 'pessoas.dart';

/// Uma mensagem do chat: texto, áudio, imagem ou enquete.
class MensagemDoChat {
  const MensagemDoChat({this.quem, this.hora = '', this.texto, this.audio, this.imagem, this.enquete});
  final String? quem;
  final String hora;
  final String? texto;
  final AudioDoChat? audio;
  final ImagemDoChat? imagem;
  final EnqueteDoChat? enquete;

  factory MensagemDoChat.deJson(Map<String, Object?> m) {
    final a = m['audio'], i = m['imagem'], e = m['enquete'];
    return MensagemDoChat(
      quem: lerTexto(m['quem']),
      hora: lerTexto(m['hora']) ?? '',
      texto: lerTexto(m['texto']),
      audio: a is Map ? AudioDoChat(lerNumero(a['duracao']) ?? 10, lerTexto(a['transcricao'])) : null,
      imagem: i == null ? null : ImagemDoChat.deJson(i),
      enquete: e is Map ? EnqueteDoChat.deJson(lerMapa(e)) : null,
    );
  }
}

class AudioDoChat {
  const AudioDoChat(this.duracao, this.transcricao);
  final double duracao;
  final String? transcricao;
}

class ImagemDoChat {
  const ImagemDoChat(this.spec, this.legenda);
  final Object? spec;
  final String? legenda;

  factory ImagemDoChat.deJson(Object? v) {
    if (v is Map) return ImagemDoChat(v['svg'] ?? v['src'] ?? v['asset'], lerTexto(v['legenda']));
    return ImagemDoChat(v, null);
  }
}

class EnqueteDoChat {
  const EnqueteDoChat(this.pergunta, this.opcoes, this.votos);
  final String pergunta;
  final List<String> opcoes;
  final List<int> votos;

  factory EnqueteDoChat.deJson(Map<String, Object?> m) {
    final opcoes = [for (final o in lerLista(m['opcoes'])) lerTexto(o) ?? ''];
    final votos = [for (final v in lerLista(m['votos'])) lerInteiro(v) ?? 0];
    while (votos.length < opcoes.length) {
      votos.add(0);
    }
    return EnqueteDoChat(lerTexto(m['pergunta']) ?? '', opcoes, votos.take(opcoes.length).toList());
  }
}

class DefChat extends DefinicaoDeBloco {
  const DefChat();
  @override
  String get tipo => 'chat';
  @override
  String get nome => 'Conversa de mensagens';
  @override
  String get grupo => 'Gêneros falsos';
  @override
  String get descricao => 'Bolhas de conversa (grupo ou dupla), com texto, áudio, imagem e enquete. Pode aparecer em sequência.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('mensagens', TipoDeCampo.lista, obrigatorio: true, nota: '{quem, texto|audio|imagem|enquete, hora}[]; audio: {duracao, transcricao?}; imagem: {svg, legenda?}; enquete: {pergunta, opcoes, votos}'),
        ParametroDeBloco('eu', TipoDeCampo.texto, nota: 'personagem que fica do lado direito'),
        ParametroDeBloco('grupo', TipoDeCampo.texto),
        ParametroDeBloco('membros', TipoDeCampo.texto),
        ParametroDeBloco('sequencia', TipoDeCampo.bool, padrao: false, nota: 'as mensagens chegam uma por vez'),
        ParametroDeBloco('digitando', TipoDeCampo.texto, nota: 'personagem que aparece digitando no fim'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => ConversaDeMensagens(
        mensagens: [for (final m in lerLista(b['mensagens'])) MensagemDoChat.deJson(lerMapa(m))],
        eu: lerTexto(b['eu']),
        grupo: lerTexto(b['grupo']),
        membros: lerTexto(b['membros']),
        sequencia: lerBool(b['sequencia']),
        digitando: lerTexto(b['digitando']),
        semente: sementeDe(b.id),
      );
}

class ConversaDeMensagens extends StatefulWidget {
  const ConversaDeMensagens({super.key, required this.mensagens, this.eu, this.grupo, this.membros, this.sequencia = false, this.digitando, this.semente = 1});
  final List<MensagemDoChat> mensagens;
  final String? eu, grupo, membros, digitando;
  final bool sequencia;
  final int semente;

  @override
  State<ConversaDeMensagens> createState() => _ConversaState();
}

class _ConversaState extends State<ConversaDeMensagens> with TickerProviderStateMixin {
  static const _passo = .9; // segundos entre mensagens na sequência
  AnimationController? _entrada;
  AnimationController? _pisca;

  double get _total => widget.mensagens.length * _passo + .7;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduzir = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final querSequencia = widget.sequencia && !reduzir && widget.mensagens.isNotEmpty;
    if (querSequencia && _entrada == null) {
      _entrada = AnimationController(vsync: this, duration: Duration(milliseconds: (_total * 1000).round()))..forward();
    }
    _garantirPisca(reduzir);
  }

  @override
  void didUpdateWidget(ConversaDeMensagens old) {
    super.didUpdateWidget(old);
    _garantirPisca(MediaQuery.maybeOf(context)?.disableAnimations ?? false);
  }

  void _garantirPisca(bool reduzir) {
    if (!reduzir && widget.digitando != null && _pisca == null) {
      _pisca = AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))..repeat(count: 6);
    }
  }

  @override
  void dispose() {
    _entrada?.dispose();
    _pisca?.dispose();
    super.dispose();
  }

  /// Quanto a mensagem [i] já entrou (0 a 1).
  Widget _entra(int i, Widget filho) {
    final ctl = _entrada;
    if (ctl == null) return filho;
    final ini = i * _passo / _total, fim = (i * _passo + .4) / _total;
    final curva = CurvedAnimation(parent: ctl, curve: Interval(ini.clamp(0, 1), fim.clamp(0, 1), curve: Curves.easeOutBack));
    return AnimatedBuilder(
      animation: curva,
      builder: (context, _) {
        final v = curva.value;
        return Opacity(
          opacity: v.clamp(0.0, 1.0),
          child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: Transform.scale(scale: .92 + .08 * v, alignment: Alignment.bottomLeft, child: filho)),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final fs = (corpo * .88).clamp(13.0, 17.0);
    final base = FonteBloco.rede.estilo(tamanho: fs, cor: c.tinta, altura: 1.4);
    final fundo = c.escuro ? const Color(0xFF1B1F22) : const Color(0xFFECE5DD);
    final doGrupo = widget.grupo != null && widget.grupo!.isNotEmpty;
    final n = widget.mensagens.length;
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: DefaultTextStyle(
          style: base,
          child: DecoratedBox(
            decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                if (doGrupo)
                  Container(
                    padding: const EdgeInsets.only(bottom: 10),
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x1A000000)))),
                    child: Row(children: [
                      Container(
                        width: 36,
                        height: 36,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(shape: BoxShape.circle, color: c.amarelo),
                        child: Text(widget.grupo!.characters.first.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF222222))),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(widget.grupo!, style: const TextStyle(fontWeight: FontWeight.w700)),
                          if ((widget.membros ?? '').isNotEmpty) Text(widget.membros!, style: TextStyle(fontSize: fs * .84, color: c.suave, height: 1.2)),
                        ]),
                      ),
                    ]),
                  ),
                for (var i = 0; i < n; i++)
                  _entra(
                    i,
                    LinhaDeMensagem(
                      m: widget.mensagens[i],
                      minha: widget.mensagens[i].quem != null && widget.mensagens[i].quem == widget.eu,
                      mostraNome: doGrupo,
                      fs: fs,
                    ),
                  ),
                if (widget.digitando != null) _entra(n, DigitandoNoChat(quem: widget.digitando!, pisca: _pisca)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Uma bolha do chat (usada também pela página `chat`).
class LinhaDeMensagem extends StatelessWidget {
  const LinhaDeMensagem({super.key, required this.m, required this.minha, required this.mostraNome, required this.fs});
  final MensagemDoChat m;
  final bool minha, mostraNome;
  final double fs;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final fundo = minha ? (c.escuro ? const Color(0xFF1F4A35) : const Color(0xFFDCF8C6)) : c.cartao;
    final pessoa = pessoaDe(m.quem);
    return LayoutBuilder(builder: (context, k) {
      return Align(
        alignment: minha ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: const EdgeInsets.only(bottom: 6),
          constraints: BoxConstraints(maxWidth: k.maxWidth * .82),
          padding: const EdgeInsets.fromLTRB(10, 6, 10, 4),
          decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 1, offset: Offset(0, 1))]),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            if (!minha && mostraNome) Text(pessoa.nome, style: TextStyle(fontSize: fs * .88, fontWeight: FontWeight.w700, color: coresDosNomes[pessoa.indice % coresDosNomes.length], height: 1.3)),
            _corpo(context, c),
            Align(alignment: Alignment.centerRight, child: Text(m.hora, style: TextStyle(fontSize: fs * .75, color: c.suave, height: 1.3))),
          ]),
        ),
      );
    });
  }

  Widget _corpo(BuildContext context, CoresBlocos c) {
    if (m.audio != null) return _AudioDaMensagem(audio: m.audio!, seed: (m.quem ?? 'x').length);
    if (m.imagem != null) {
      final i = m.imagem!;
      return Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        ClipRRect(borderRadius: BorderRadius.circular(8), child: SizedBox(width: 200, child: imagemOuIlustracao(context, i.spec, alt: i.legenda ?? 'imagem da conversa'))),
        if ((i.legenda ?? '').isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: TextoRico(i.legenda)),
      ]);
    }
    if (m.enquete != null) return _EnqueteDaMensagem(enquete: m.enquete!, fs: fs);
    return TextoRico(m.texto ?? '');
  }
}

/// Os três pontinhos de quem está digitando.
class DigitandoNoChat extends StatelessWidget {
  const DigitandoNoChat({super.key, required this.quem, required this.pisca});
  final String quem;
  final AnimationController? pisca;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    Widget bolinha(int i) {
      Widget ponto(double op) => Container(
            width: 7,
            height: 7,
            margin: EdgeInsets.only(left: i == 0 ? 0 : 3),
            decoration: BoxDecoration(shape: BoxShape.circle, color: c.suave.withValues(alpha: op)),
          );
      final ctl = pisca;
      if (ctl == null) return ponto(.7);
      return AnimatedBuilder(
        animation: ctl,
        builder: (context, _) => ponto(.3 + .6 * (.5 + .5 * math.sin(2 * math.pi * (ctl.value - i * .2)))),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Semantics(
        label: '${pessoaDe(quem).nome} digitando',
        child: Container(
          margin: const EdgeInsets.only(top: 2),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          decoration: BoxDecoration(color: c.cartao, borderRadius: BorderRadius.circular(12)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [bolinha(0), bolinha(1), bolinha(2)]),
        ),
      ),
    );
  }
}

class _AudioDaMensagem extends StatefulWidget {
  const _AudioDaMensagem({required this.audio, required this.seed});
  final AudioDoChat audio;
  final int seed;

  @override
  State<_AudioDaMensagem> createState() => _AudioDaMensagemState();
}

class _AudioDaMensagemState extends State<_AudioDaMensagem> {
  late final ReprodutorSimulado _r = ReprodutorSimulado(duracao: widget.audio.duracao)..addListener(() => setState(() {}));

  @override
  void dispose() {
    _r.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    const barras = 26;
    final alturas = [for (var i = 0; i < barras; i++) .25 + .75 * ((math.sin((i + 1) * (widget.seed + 2) * 1.7) + 1) / 2)];
    final ligadas = (_r.t / widget.audio.duracao * barras).floor();
    final falta = widget.audio.duracao - _r.t;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      ConstrainedBox(
        constraints: const BoxConstraints(minWidth: 190),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Semantics(
            button: true,
            label: _r.tocando ? 'Pausar áudio' : 'Ouvir áudio',
            child: GestureDetector(
              key: const ValueKey('audio'),
              onTap: () {
                AmbienteDaLicao.tocar(context, Efeito.pegar);
                _r.alternar();
              },
              child: Container(
                width: 36,
                height: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: c.roxo),
                child: IconeDesenhado(_r.tocando ? TipoDeIcone.pausa : TipoDeIcone.play, tamanho: 18),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: SizedBox(
              height: 26,
              width: 120,
              child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
                for (var i = 0; i < barras; i++)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: .6),
                      child: Align(
                        child: FractionallySizedBox(heightFactor: alturas[i], widthFactor: 1, child: DecoratedBox(decoration: BoxDecoration(color: i < ligadas ? c.roxo : const Color(0x807F7F7F), borderRadius: BorderRadius.circular(2)))),
                      ),
                    ),
                  ),
              ]),
            ),
          ),
          const SizedBox(width: 8),
          Text(formatarTempo(_r.tocando || _r.t > 0 ? falta : widget.audio.duracao), style: TextStyle(fontSize: 12, color: c.suave)),
        ]),
      ),
      if ((widget.audio.transcricao ?? '').isNotEmpty)
        Container(
          margin: const EdgeInsets.only(top: 4),
          padding: const EdgeInsets.only(top: 3),
          decoration: BoxDecoration(border: Border(top: BorderSide(color: c.linha))),
          child: DefaultTextStyle.merge(style: TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: c.suave), child: TextoRico(widget.audio.transcricao)),
        ),
    ]);
  }
}

class _EnqueteDaMensagem extends StatefulWidget {
  const _EnqueteDaMensagem({required this.enquete, required this.fs});
  final EnqueteDoChat enquete;
  final double fs;

  @override
  State<_EnqueteDaMensagem> createState() => _EnqueteDaMensagemState();
}

class _EnqueteDaMensagemState extends State<_EnqueteDaMensagem> {
  late final List<int> _votos = [...widget.enquete.votos];
  int? _meu;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final e = widget.enquete;
    final total = _votos.fold<int>(0, (a, b) => a + b);
    final votou = _meu != null;
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 210),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          IconeDesenhado(TipoDeIcone.enquete, cor: c.roxoTexto, tamanho: 16),
          const SizedBox(width: 6),
          Expanded(child: Text(e.pergunta, style: const TextStyle(fontWeight: FontWeight.w700))),
        ]),
        const SizedBox(height: 5),
        for (var i = 0; i < e.opcoes.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 5),
            child: GestureDetector(
              key: ValueKey('opcao$i'),
              behavior: HitTestBehavior.opaque,
              onTap: votou
                  ? null
                  : () {
                      AmbienteDaLicao.tocar(context, Efeito.encaixar);
                      setState(() {
                        _meu = i;
                        _votos[i]++;
                      });
                    },
              child: Container(
                constraints: const BoxConstraints(minHeight: 36),
                decoration: BoxDecoration(
                  border: Border.all(color: _meu == i ? c.roxo : c.linha, width: _meu == i ? 2 : 1.4),
                  borderRadius: BorderRadius.circular(10),
                  color: c.cartao,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(children: [
                    Positioned.fill(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: AnimatedFractionallySizedBox(
                          duration: const Duration(milliseconds: 600),
                          curve: Curves.easeOutCubic,
                          widthFactor: votou && total > 0 ? _votos[i] / total : 0,
                          heightFactor: 1,
                          child: ColoredBox(color: c.narracao),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                      child: Row(children: [
                        Expanded(child: Text(e.opcoes[i], style: TextStyle(fontSize: widget.fs * .95))),
                        if (votou) Text('${(_votos[i] / total * 100).round()}%', style: const TextStyle(fontWeight: FontWeight.w700)),
                      ]),
                    ),
                  ]),
                ),
              ),
            ),
          ),
        Text(votou ? '$total votos' : 'Toque para votar', style: TextStyle(fontSize: 12, color: c.suave)),
      ]),
    );
  }
}
