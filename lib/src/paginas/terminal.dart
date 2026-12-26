import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../licao/ambiente.dart';
import '../licao/estado.dart';
import '../licao/pagina_view.dart';
import '../modelo/licao.dart';
import '../modelo/valores.dart';
import '../registro/definicao.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';
import 'definicao.dart';

const _fundo = Color(0xFF0B0F0B);
const _verde = Color(0xFF9CFF9C);
const _barra = Color(0xFF1B241B);
const _verdeApagado = Color(0xFF7BCC7B);

/// Tela preta de computador antigo: o texto aparece letra a letra e os
/// comandos esperam o aluno tocar.
class DefTerminal extends DefinicaoDePagina {
  const DefTerminal();

  @override
  String get tipo => 'terminal';
  @override
  String get nome => 'Terminal';
  @override
  String get subtitulo => 'computador antigo';
  @override
  String get descricao => 'Tela preta com texto aparecendo letra a letra e comandos que o aluno aciona. Para computação.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('titulo', TipoDeCampo.texto, padrao: 'moore@lab'),
        ParametroDeBloco('roteiro', TipoDeCampo.lista, obrigatorio: true, nota: '{saida, prompt?} ou {comando, saida}[]'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => PaginaDeTerminal(pagina: pagina, contexto: contexto);
}

class PaginaDeTerminal extends StatefulWidget {
  const PaginaDeTerminal({super.key, required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  State<PaginaDeTerminal> createState() => _TerminalState();
}

class _TerminalState extends State<PaginaDeTerminal> with SingleTickerProviderStateMixin implements PassosDaPagina {
  static const _porLetra = Duration(milliseconds: 18);

  late final List<Map<String, Object?>> _fila = [for (final s in lerLista(widget.pagina.dados['roteiro'])) lerMapa(s)];
  final _rolagem = ScrollController();
  final _saida = StringBuffer();
  AnimationController? _cursor;
  Timer? _timer;

  /// O que ainda falta digitar do trecho atual.
  String _restante = '';
  VoidCallback? _depois;
  Map<String, Object?>? _comando;
  bool _reduzir = false, _iniciado = false, _terminou = false;

  bool get _digitando => _timer != null;

  @override
  bool get temMais => !_terminou;
  @override
  bool get temAnterior => false;
  @override
  String? get rotuloDoAvancar => _comando != null ? 'Rodar comando' : null;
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
      _tudo();
    } else {
      _seguir();
    }
  }

  @override
  void didUpdateWidget(PaginaDeTerminal old) {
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
    _cursor?.dispose();
    _rolagem.dispose();
    super.dispose();
  }

  /// Próximo item do roteiro: texto que sai sozinho ou comando que espera.
  void _seguir() {
    if (!mounted) return;
    if (_fila.isEmpty) return _fim();
    final s = _fila.removeAt(0);
    final comando = lerTexto(s['comando']);
    if (comando != null) {
      setState(() => _comando = s);
      widget.contexto.controlador?.avisar();
      _rolarParaOFim();
      return;
    }
    final prompt = lerBool(s['prompt']);
    if (prompt) _saida.write(r'$ ');
    _digitar('${lerTexto(s['saida']) ?? ''}\n', _seguir);
  }

  /// O aluno tocou no comando: ele aparece na tela e a saída é digitada.
  void _rodar() {
    final s = _comando;
    if (s == null) return;
    final a = AmbienteDaLicao.maybeDe(context);
    a?.sons?.tocar(Efeito.pegar);
    a?.estado.emitir(EventoDaLicao(widget.pagina.id, 'rodou', valores: {'comando': lerTexto(s['comando'])}));
    setState(() {
      _comando = null;
      _saida.write('\$ ${lerTexto(s['comando'])}\n');
    });
    _digitar('${lerTexto(s['saida']) ?? ''}\n', _seguir);
  }

  void _digitar(String texto, VoidCallback depois) {
    if (_reduzir || texto.isEmpty) {
      setState(() => _saida.write(texto));
      _rolarParaOFim();
      depois();
      return;
    }
    _restante = texto;
    _depois = depois;
    _timer?.cancel();
    _timer = Timer.periodic(_porLetra, (_) {
      if (!mounted) return;
      setState(() {
        _saida.write(_restante[0]);
        _restante = _restante.substring(1);
      });
      _rolarParaOFim();
      if (_restante.isEmpty) _acabouDeDigitar();
    });
  }

  void _acabouDeDigitar() {
    _timer?.cancel();
    _timer = null;
    final d = _depois;
    _depois = null;
    d?.call();
  }

  /// Termina na hora o trecho que está sendo digitado.
  void _pularDigitacao() {
    if (!_digitando) return;
    _timer?.cancel();
    _timer = null;
    setState(() => _saida.write(_restante));
    _restante = '';
    _rolarParaOFim();
    final d = _depois;
    _depois = null;
    d?.call();
  }

  void _fim() {
    if (_terminou) return;
    setState(() => _terminou = true);
    _cursor ??= AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(count: 20);
    widget.contexto.controlador?.avisar();
    widget.contexto.aoMostrarTudo?.call();
    _rolarParaOFim();
  }

  /// Sem animação: o roteiro inteiro, com os comandos já rodados.
  void _tudo() {
    _timer?.cancel();
    _timer = null;
    if (_restante.isNotEmpty) _saida.write(_restante);
    _restante = '';
    _depois = null;
    final pendente = _comando;
    _comando = null;
    if (pendente != null) _saida.write('\$ ${lerTexto(pendente['comando'])}\n${lerTexto(pendente['saida']) ?? ''}\n');
    while (_fila.isNotEmpty) {
      final s = _fila.removeAt(0);
      final comando = lerTexto(s['comando']);
      if (comando != null) {
        _saida.write('\$ $comando\n');
      } else if (lerBool(s['prompt'])) {
        _saida.write(r'$ ');
      }
      _saida.write('${lerTexto(s['saida']) ?? ''}\n');
    }
    _terminou = true;
    _cursor ??= AnimationController(vsync: this, duration: const Duration(seconds: 1))..repeat(count: 20);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.contexto.controlador?.avisar();
      widget.contexto.aoMostrarTudo?.call();
    });
  }

  @override
  bool proximo() {
    if (_terminou) return false;
    if (_digitando) {
      _pularDigitacao();
      return true;
    }
    if (_comando != null) {
      _rodar();
      return true;
    }
    return false;
  }

  @override
  void mostrarTudo() {
    if (_terminou) return;
    setState(_tudo);
    _rolarParaOFim();
  }

  void _rolarParaOFim() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_rolagem.hasClients) return;
      _rolagem.jumpTo(_rolagem.position.maxScrollExtent);
    });
  }

  @override
  Widget build(BuildContext context) {
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final estilo = FonteBloco.sistema.estilo(tamanho: 18 * k, cor: _verde, altura: 1.25).copyWith(
      shadows: const [Shadow(color: Color(0x8078FF78), blurRadius: 6)],
    );
    final titulo = lerTexto(widget.pagina.dados['titulo']) ?? 'moore@lab';

    final barra = Container(
      color: _barra,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(children: [
        for (var i = 0; i < 3; i++) Container(width: 11, height: 11, margin: const EdgeInsets.only(right: 6), decoration: const BoxDecoration(color: Color(0xFF335555), shape: BoxShape.circle)),
        const SizedBox(width: 2),
        Flexible(child: Text(titulo, maxLines: 1, overflow: TextOverflow.ellipsis, style: FonteBloco.sistema.estilo(tamanho: 12.5 * k, cor: _verdeApagado))),
      ]),
    );

    final corpo = Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 40),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
        Semantics(liveRegion: true, child: Text(_saida.toString(), style: estilo)),
        if (_comando != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Text(r'$ ', style: estilo),
              Flexible(child: _BotaoDeComando(lerTexto(_comando!['comando']) ?? '', estilo: estilo, aoTocar: _rodar)),
            ]),
          ),
        if (_terminou && _cursor != null)
          AnimatedBuilder(
            animation: _cursor!,
            builder: (context, _) => Opacity(opacity: _cursor!.value < .5 ? 1 : 0, child: Text('_', style: estilo)),
          ),
      ]),
    );

    return TemaBlocos.trocar(
      context,
      child: LayoutBuilder(
        builder: (context, c) {
          final limitada = c.hasBoundedHeight && widget.contexto.rolar;
          return ColoredBox(
            color: _fundo,
            child: Column(mainAxisSize: limitada ? MainAxisSize.max : MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              barra,
              if (limitada) Expanded(child: SingleChildScrollView(controller: _rolagem, child: corpo)) else corpo,
            ]),
          );
        },
      ),
    );
  }
}

class _BotaoDeComando extends StatelessWidget {
  const _BotaoDeComando(this.texto, {required this.estilo, required this.aoTocar});
  final String texto;
  final TextStyle estilo;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: texto,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: aoTocar,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: DecoratedBox(
              decoration: BoxDecoration(border: Border.all(color: _verde, width: 2)),
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6), child: Text(texto, style: estilo)),
            ),
          ),
        ),
      );
}
