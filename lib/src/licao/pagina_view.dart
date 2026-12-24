import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../comum/moldura.dart';
import '../fundos/fundo.dart';
import '../modelo/licao.dart';
import '../registro/bloco_view.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';
import 'ambiente.dart';
import 'estado.dart';

/// O que uma página expõe para o botão avançar do app: passos internos
/// (blocos escondidos, cartas, folhas de livro, stories).
abstract interface class PassosDaPagina {
  /// Ainda há passo adiante antes de a página acabar.
  bool get temMais;

  /// Dá para voltar um passo (cartas, folhas, stories).
  bool get temAnterior;

  /// Avança um passo. Devolve false se já estava no fim.
  bool proximo();

  /// Volta um passo. Devolve false se já estava no começo.
  bool anterior();

  /// Mostra tudo de uma vez.
  void mostrarTudo();

  /// Texto sugerido para o botão avançar ("Próximo cartão", "Virar a folha").
  /// Null deixa o app usar o dele.
  String? get rotuloDoAvancar;
}

/// Comanda uma página de fora (o botão avançar do app).
class ControladorDePagina extends ChangeNotifier {
  PassosDaPagina? _p;

  /// A página chama ao nascer; [soltar] ao sair.
  void ligar(PassosDaPagina p) => _p = p;
  void soltar(PassosDaPagina p) {
    if (_p == p) _p = null;
  }

  /// Ainda há passo escondido (bloco, carta, folha).
  bool get temMais => _p?.temMais ?? false;
  bool get temAnterior => _p?.temAnterior ?? false;

  /// Avança um passo. Devolve false se já estava tudo à mostra.
  bool proximo() => _p?.proximo() ?? false;
  bool anterior() => _p?.anterior() ?? false;

  /// Texto que a página sugere para o botão avançar.
  String? get rotuloDoAvancar => _p?.rotuloDoAvancar;

  /// Para as páginas avisarem que o estado mudou.
  void avisar() => notifyListeners();

  /// Mostra tudo de uma vez.
  void mostrarTudo() => _p?.mostrarTudo();
}

/// Página de conteúdo: fundo, blocos e o jeito de revelar.
///
/// `revelar: tudo` (padrão): os blocos entram em cascata ao abrir, 140 ms
/// um do outro, até 1,8 s; sem animação ao voltar na página ou com
/// "reduzir movimento". `revelar: bloco`: abre mostrando os títulos e o
/// primeiro bloco de conteúdo; cada toque revela o próximo.
class PaginaDeConteudo extends StatefulWidget {
  const PaginaDeConteudo({
    super.key,
    required this.pagina,
    this.controlador,
    this.aoMostrarTudo,
    this.rolar = true,
    this.padding = const EdgeInsets.fromLTRB(20, 20, 20, 32),
    this.larguraMaxima = 680,
  });

  final Pagina pagina;
  final ControladorDePagina? controlador;

  /// Chamado quando o último bloco aparece (libera o avançar).
  final VoidCallback? aoMostrarTudo;

  /// Põe a página num [SingleChildScrollView]. Desligue se o app já rola.
  final bool rolar;
  final EdgeInsets padding;
  final double larguraMaxima;

  @override
  State<PaginaDeConteudo> createState() => _PaginaState();
}

class _PaginaState extends State<PaginaDeConteudo> with SingleTickerProviderStateMixin implements PassosDaPagina {
  late final AnimationController _cascata = AnimationController(vsync: this);
  late int _visiveis;
  bool _iniciado = false;
  bool _semAnimacao = false;

  static const _entre = 140, _duracao = 380, _teto = 1800;

  bool get _porBloco => widget.pagina.revelar == 'bloco';
  bool get _temMais => _visiveis < widget.pagina.blocos.length;

  @override
  bool get temMais => _temMais;
  @override
  bool get temAnterior => false;
  @override
  String? get rotuloDoAvancar => null;
  @override
  bool anterior() => false;
  @override
  bool proximo() => _proximo();
  @override
  void mostrarTudo() => _mostrarTudo();

  EstadoDaLicao? get _estado => AmbienteDaLicao.maybeDe(context)?.estado;

  @override
  void initState() {
    super.initState();
    widget.controlador?.ligar(this);
    _visiveis = widget.pagina.blocos.length;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_iniciado) return;
    _iniciado = true;
    final vista = widget.pagina.id.isNotEmpty && (_estado?.paginasVistas.contains(widget.pagina.id) ?? false);
    _semAnimacao = vista || (MediaQuery.maybeDisableAnimationsOf(context) ?? false);
    if (_porBloco && !vista) _visiveis = _inicioPorBloco();
    final n = widget.pagina.blocos.length;
    final total = math.min(_teto, (n - 1) * _entre) + _duracao;
    _cascata.duration = Duration(milliseconds: math.max(1, total));
    if (_semAnimacao || _porBloco) {
      _cascata.value = 1;
    } else {
      _cascata.forward();
    }
    if (widget.pagina.id.isNotEmpty) _estado?.paginasVistas.add(widget.pagina.id);
    if (!_temMais) WidgetsBinding.instance.addPostFrameCallback((_) => widget.aoMostrarTudo?.call());
  }

  /// Títulos do começo não contam: aparecem junto com o 1º bloco de conteúdo.
  int _inicioPorBloco() {
    final b = widget.pagina.blocos;
    var i = 0;
    while (i < b.length && b[i].tipo == 'titulo') {
      i++;
    }
    return math.min(b.length, i + 1);
  }

  @override
  void didUpdateWidget(PaginaDeConteudo old) {
    super.didUpdateWidget(old);
    if (old.controlador != widget.controlador) {
      old.controlador?.soltar(this);
      widget.controlador?.ligar(this);
    }
  }

  @override
  void dispose() {
    widget.controlador?.soltar(this);
    _cascata.dispose();
    super.dispose();
  }

  bool _proximo() {
    if (!_temMais) return false;
    final a = AmbienteDaLicao.maybeDe(context);
    setState(() {
      _visiveis++;
      // Títulos seguidos entram junto com o bloco depois deles.
      while (_temMais && widget.pagina.blocos[_visiveis - 1].tipo == 'titulo') {
        _visiveis++;
      }
    });
    a?.sons?.tocar(Efeito.adicionar);
    a?.estado.emitir(EventoDaLicao(widget.pagina.id, 'revelou', valores: {'visiveis': _visiveis}));
    widget.controlador?.avisar();
    if (!_temMais) widget.aoMostrarTudo?.call();
    return true;
  }

  void _mostrarTudo() {
    if (!_temMais) return;
    setState(() => _visiveis = widget.pagina.blocos.length);
    widget.controlador?.avisar();
    widget.aoMostrarTudo?.call();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.pagina;
    final blocos = p.blocos;
    final filhos = <Widget>[];
    for (var i = 0; i < _visiveis; i++) {
      final b = blocos[i];
      final topo = i == 0 || b.tunes.espaco != null || blocos[i - 1].tunes.espaco != null ? 0.0 : 14.0;
      Widget w = BlocoView(b, key: ValueKey('${b.id}#$i'));
      if (_porBloco && !_semAnimacao && i >= _inicioPorBloco()) {
        w = _Surgir(key: ValueKey('surgir-${b.id}#$i'), child: w);
      } else if (!_semAnimacao && !_porBloco) {
        final inicio = math.min(_teto, i * _entre).toDouble();
        final fim = inicio + _duracao;
        final total = _cascata.duration!.inMilliseconds.toDouble();
        final curva = CurvedAnimation(parent: _cascata, curve: Interval(inicio / total, math.min(1, fim / total), curve: Curves.easeOutCubic));
        w = _Cascata(animacao: curva, child: w);
      }
      filhos.add(Padding(padding: EdgeInsets.only(top: topo), child: w));
    }
    if (_temMais) filhos.add(_DicaDeToque(aoTocar: _proximo));

    Widget corpo = Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: filhos);
    if (p.fonte != null) {
      final f = FonteBloco.porNome(p.fonte);
      if (f != null) corpo = DefaultTextStyle.merge(style: f.estilo(tamanho: TemaBlocos.tamanhoDe(context)), child: corpo);
    }
    if (p.traco == 'mao' || p.traco == 'limpo') corpo = TracoDoBloco(mao: p.traco == 'mao', child: corpo);
    corpo = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(constraints: BoxConstraints(maxWidth: widget.larguraMaxima), child: Padding(padding: widget.padding, child: corpo)),
    );
    if (_porBloco && _temMais) {
      corpo = GestureDetector(behavior: HitTestBehavior.translucent, onTap: _proximo, child: corpo);
    }
    Widget pagina = FundoDaPagina(fundo: p.fundo, cor: p.cor, child: corpo);
    if (widget.rolar) {
      final conteudo = pagina;
      pagina = LayoutBuilder(
        builder: (context, c) => SingleChildScrollView(
          child: ConstrainedBox(constraints: BoxConstraints(minHeight: c.maxHeight.isFinite ? c.maxHeight : 0), child: conteudo),
        ),
      );
    }
    return pagina;
  }
}

class _Cascata extends AnimatedWidget {
  const _Cascata({required Animation<double> animacao, required this.child}) : super(listenable: animacao);
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    return Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 12 * (1 - t)), child: child));
  }
}

/// Bloco revelado por toque: sobe e aparece.
class _Surgir extends StatefulWidget {
  const _Surgir({super.key, required this.child});
  final Widget child;

  @override
  State<_Surgir> createState() => _SurgirState();
}

class _SurgirState extends State<_Surgir> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 380))..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _Cascata(animacao: CurvedAnimation(parent: _c, curve: Curves.easeOutCubic), child: widget.child);
}

/// "Toque para continuar" no fim da página bloco a bloco.
class _DicaDeToque extends StatefulWidget {
  const _DicaDeToque({required this.aoTocar});
  final VoidCallback aoTocar;

  @override
  State<_DicaDeToque> createState() => _DicaDeToqueState();
}

class _DicaDeToqueState extends State<_DicaDeToque> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _c.value = .5;
    } else if (!_c.isAnimating) {
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    return Semantics(
      button: true,
      label: 'Mostrar o próximo trecho',
      child: GestureDetector(
        onTap: widget.aoTocar,
        child: Padding(
          padding: const EdgeInsets.only(top: 22),
          child: FadeTransition(
            opacity: Tween(begin: .45, end: 1.0).animate(_c),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(width: 8, height: 8, decoration: BoxDecoration(color: c.roxo, shape: BoxShape.circle)),
              const SizedBox(width: 8),
              Text('toque para continuar', style: FonteBloco.titulo.estilo(tamanho: 15, cor: c.roxoTexto, peso: FontWeight.w700)),
            ]),
          ),
        ),
      ),
    );
  }
}
