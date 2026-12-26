import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../blocos/redes/chat.dart';
import '../blocos/redes/pessoas.dart';
import '../comum/moldura.dart';
import '../licao/ambiente.dart';
import '../licao/estado.dart';
import '../licao/pagina_view.dart';
import '../modelo/licao.dart';
import '../modelo/valores.dart';
import '../registro/definicao.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';
import 'definicao.dart';

/// Conversa de grupo que o aluno conduz: as mensagens chegam sozinhas e,
/// nos pontos de escolha, ele responde tocando numa das opções.
class DefChatPagina extends DefinicaoDePagina {
  const DefChatPagina();

  @override
  String get tipo => 'chat';
  @override
  String get nome => 'Chat com escolhas';
  @override
  String get subtitulo => 'conversa de grupo';
  @override
  String get descricao => 'Mensagens chegam com "digitando…". Num ponto de escolha o aluno toca numa resposta, que sai como dele, e a conversa segue por esse caminho.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('grupo', TipoDeCampo.texto),
        ParametroDeBloco('membros', TipoDeCampo.texto),
        ParametroDeBloco('eu', TipoDeCampo.texto, nota: 'personagem do aluno (lado direito)'),
        ParametroDeBloco('roteiro', TipoDeCampo.lista, obrigatorio: true, nota: 'mensagem[]: {quem, texto, hora} ou {hora, opcoes: [{texto, seguir: mensagem[]}]}'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => PaginaDeChat(pagina: pagina, contexto: contexto);
}

class _Opcao {
  const _Opcao(this.texto, this.seguir);
  final String texto;
  final List<Map<String, Object?>> seguir;
}

class PaginaDeChat extends StatefulWidget {
  const PaginaDeChat({super.key, required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  State<PaginaDeChat> createState() => _ChatState();
}

class _ChatState extends State<PaginaDeChat> with TickerProviderStateMixin implements PassosDaPagina {
  static const _tempoDigitando = Duration(milliseconds: 900);
  static const _entreMensagens = Duration(milliseconds: 700);

  final _mostradas = <MensagemDoChat>[];
  late final List<Map<String, Object?>> _fila = [for (final m in lerLista(widget.pagina.dados['roteiro'])) lerMapa(m)];
  final _rolagem = ScrollController();
  AnimationController? _pisca;
  List<_Opcao>? _opcoes;
  String _horaDaEscolha = '';
  String? _digitando;
  Map<String, Object?>? _chegando;
  Timer? _timer;
  bool _reduzir = false, _iniciado = false, _terminou = false;

  String? get _eu => lerTexto(widget.pagina.dados['eu']);

  @override
  bool get temMais => _fila.isNotEmpty || _chegando != null;
  @override
  bool get temAnterior => false;
  @override
  String? get rotuloDoAvancar => null;
  @override
  bool anterior() => false;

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
    if (_reduzir) {
      _correrAteAEscolha();
    } else {
      _seguir();
    }
  }

  @override
  void didUpdateWidget(PaginaDeChat old) {
    super.didUpdateWidget(old);
    if (old.contexto.controlador != widget.contexto.controlador) {
      old.contexto.controlador?.soltar(this);
      widget.contexto.controlador?.ligar(this);
    }
  }

  @override
  void dispose() {
    widget.contexto.controlador?.soltar(this);
    _timer?.cancel();
    _pisca?.dispose();
    _rolagem.dispose();
    super.dispose();
  }

  /// Próximo passo do roteiro: uma mensagem (com "digitando") ou uma escolha.
  void _seguir() {
    if (!mounted) return;
    if (_fila.isEmpty) return _fim();
    final item = _fila.first;
    if (item['opcoes'] != null) {
      _fila.removeAt(0);
      setState(() {
        _horaDaEscolha = lerTexto(item['hora']) ?? '';
        _opcoes = [
          for (final o in lerLista(item['opcoes']))
            _Opcao(lerTexto(lerMapa(o)['texto']) ?? '', [for (final s in lerLista(lerMapa(o)['seguir'])) lerMapa(s)]),
        ];
      });
      _rolarParaOFim();
      return;
    }
    _fila.removeAt(0);
    _chegando = item;
    final minha = item['quem'] != null && lerTexto(item['quem']) == _eu;
    if (!minha) {
      setState(() => _digitando = lerTexto(item['quem']));
      (_pisca ??= AnimationController(vsync: this, duration: const Duration(milliseconds: 1000))).repeat(count: 6);
      _rolarParaOFim();
    }
    _timer?.cancel();
    _timer = Timer(minha ? const Duration(milliseconds: 450) : _tempoDigitando, _entregar);
  }

  /// A mensagem que estava a caminho aparece e o próximo passo é marcado.
  void _entregar() {
    if (!mounted) return;
    final m = _chegando;
    if (m == null) return;
    _chegando = null;
    _pisca?.stop();
    setState(() {
      _digitando = null;
      _mostradas.add(MensagemDoChat.deJson(m));
    });
    AmbienteDaLicao.maybeDe(context)?.sons?.tocar(Efeito.adicionar);
    widget.contexto.controlador?.avisar();
    _rolarParaOFim();
    _timer?.cancel();
    _timer = Timer(_entreMensagens, _seguir);
  }

  void _fim() {
    if (_terminou) return;
    _terminou = true;
    widget.contexto.controlador?.avisar();
    widget.contexto.aoMostrarTudo?.call();
  }

  /// Sem animação: tudo chega de uma vez, até a próxima escolha.
  void _correrAteAEscolha() {
    while (_fila.isNotEmpty) {
      final item = _fila.first;
      if (item['opcoes'] != null) {
        _fila.removeAt(0);
        _horaDaEscolha = lerTexto(item['hora']) ?? '';
        _opcoes = [
          for (final o in lerLista(item['opcoes']))
            _Opcao(lerTexto(lerMapa(o)['texto']) ?? '', [for (final s in lerLista(lerMapa(o)['seguir'])) lerMapa(s)]),
        ];
        return;
      }
      _fila.removeAt(0);
      _mostradas.add(MensagemDoChat.deJson(item));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _fim());
  }

  @override
  bool proximo() {
    if (_opcoes != null) return false;
    if (_chegando != null) {
      _entregar();
      return true;
    }
    if (_fila.isEmpty) return false;
    _timer?.cancel();
    _seguir();
    return true;
  }

  @override
  void mostrarTudo() {
    _timer?.cancel();
    _chegando = null;
    _pisca?.stop();
    setState(() {
      _digitando = null;
      if (_opcoes == null) _correrAteAEscolha();
    });
    _rolarParaOFim();
  }

  void _escolher(int i) {
    final op = _opcoes![i];
    final a = AmbienteDaLicao.maybeDe(context);
    a?.sons?.tocar(Efeito.adicionar);
    a?.estado.emitir(EventoDaLicao(widget.pagina.id, 'escolheu', valores: {'indice': i, 'texto': op.texto}));
    setState(() {
      _opcoes = null;
      _mostradas.add(MensagemDoChat(quem: _eu, texto: op.texto, hora: _horaDaEscolha));
      _fila.insertAll(0, op.seguir);
    });
    widget.contexto.controlador?.avisar();
    _rolarParaOFim();
    if (_reduzir) {
      _correrAteAEscolha();
      setState(() {});
      _rolarParaOFim();
    } else {
      _timer?.cancel();
      _timer = Timer(_entreMensagens, _seguir);
    }
  }

  void _rolarParaOFim() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_rolagem.hasClients) return;
      final fim = _rolagem.position.maxScrollExtent;
      if (_reduzir) {
        _rolagem.jumpTo(fim);
      } else {
        _rolagem.animateTo(fim, duration: const Duration(milliseconds: 260), curve: Curves.easeOut);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final d = widget.pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final fs = (15 * k).clamp(13.0, 17.0);
    final grupo = lerTexto(d['grupo']) ?? '';
    final membros = lerTexto(d['membros']) ?? '';
    final fundo = c.escuro ? const Color(0xFF1B1F22) : const Color(0xFFECE5DD);
    final doGrupo = grupo.isNotEmpty;

    final cabeca = Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: BoxDecoration(color: c.escuro ? const Color(0xFF232A2E) : const Color(0xFFF7F3EC), border: Border(bottom: BorderSide(color: c.linha))),
      child: Row(children: [
        Container(
          width: 38,
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(shape: BoxShape.circle, color: c.amarelo),
          child: Text(grupo.isEmpty ? '?' : grupo.characters.first.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF222222))),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            Text(grupo, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
            if (membros.isNotEmpty) Text(membros, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: fs * .84, color: c.suave, height: 1.2)),
          ]),
        ),
      ]),
    );

    final mensagens = ListView(
      controller: _rolagem,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      children: [
        for (var i = 0; i < _mostradas.length; i++)
          _Entra(
            key: ValueKey('msg-$i'),
            instantaneo: _reduzir,
            child: LinhaDeMensagem(
              m: _mostradas[i],
              minha: _mostradas[i].quem != null && _mostradas[i].quem == _eu,
              mostraNome: doGrupo,
              fs: fs,
            ),
          ),
        if (_digitando != null) DigitandoNoChat(quem: _digitando!, pisca: _reduzir ? null : _pisca),
      ],
    );

    final escolhas = _opcoes == null
        ? const SizedBox.shrink()
        : Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            decoration: BoxDecoration(color: c.escuro ? const Color(0xFF232A2E) : const Color(0xFFF7F3EC), border: Border(top: BorderSide(color: c.linha))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text('Responder como ${pessoaDe(_eu).nome}', style: FonteBloco.titulo.estilo(tamanho: fs * .85, cor: c.suave, peso: FontWeight.w700)),
              ),
              for (var i = 0; i < _opcoes!.length; i++)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Semantics(
                    button: true,
                    label: _opcoes![i].texto,
                    excludeSemantics: true,
                    child: GestureDetector(
                      onTap: () => _escolher(i),
                      behavior: HitTestBehavior.opaque,
                      child: Moldura(
                        fundo: c.cartao,
                        borda: c.roxo,
                        raio: 18,
                        semente: i + 3,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        child: Text(_opcoes![i].texto, style: TextStyle(fontWeight: FontWeight.w600, color: c.tinta, height: 1.3)),
                      ),
                    ),
                  ),
                ),
            ]),
          );

    return LayoutBuilder(builder: (context, caixa) {
      final alto = caixa.maxHeight.isFinite ? caixa.maxHeight : 560.0;
      return SizedBox(
        height: alto,
        child: DecoratedBox(
          decoration: BoxDecoration(color: fundo),
          child: DefaultTextStyle(
            style: FonteBloco.rede.estilo(tamanho: fs, cor: c.tinta, altura: 1.4),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (doGrupo) cabeca,
              Expanded(child: mensagens),
              escolhas,
            ]),
          ),
        ),
      );
    });
  }
}

/// A mensagem sobe e aparece quando chega.
class _Entra extends StatelessWidget {
  const _Entra({super.key, required this.child, required this.instantaneo});
  final Widget child;
  final bool instantaneo;

  @override
  Widget build(BuildContext context) {
    if (instantaneo) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutBack,
      builder: (context, v, filho) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: Transform.scale(scale: .92 + .08 * v, alignment: Alignment.bottomLeft, child: filho)),
      ),
      child: child,
    );
  }
}
