import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../comum/botao.dart';
import '../comum/moldura.dart';
import '../fundos/fundo.dart';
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
import 'definicao.dart';

/// Pilha de cartas para arrastar para o lado (ou usar os botões).
class DefCartas extends DefinicaoDePagina {
  const DefCartas();

  @override
  String get tipo => 'cartas';
  @override
  String get nome => 'Swipe cards';
  @override
  String get subtitulo => 'resumo em cartas';
  @override
  String get descricao => 'Pilha de cartas coloridas: arraste para o lado ou toque em Próxima. O avançar do app passa de carta em carta.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('titulo', TipoDeCampo.textoRico),
        ParametroDeBloco('cartas', TipoDeCampo.lista, obrigatorio: true, nota: '{titulo, texto, cor?}[]'),
        ParametroDeBloco('corCartas', TipoDeCampo.cor, nota: 'cor das cartas sem `cor` própria'),
        ParametroDeBloco('fundo', TipoDeCampo.opcao, padrao: 'padrao', opcoes: Pagina.fundos),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => PaginaDeCartas(pagina: pagina, contexto: contexto);
}

class PaginaDeCartas extends StatefulWidget {
  const PaginaDeCartas({super.key, required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  State<PaginaDeCartas> createState() => _CartasState();
}

class _CartasState extends State<PaginaDeCartas> implements PassosDaPagina {
  late final List<Map<String, Object?>> _cartas = [for (final c in lerLista(widget.pagina.dados['cartas'])) lerMapa(c)];
  int _i = 0;
  double _dx = 0;
  bool _arrastando = false;

  @override
  bool get temMais => _i < _cartas.length - 1;
  @override
  bool get temAnterior => _i > 0;
  @override
  String? get rotuloDoAvancar => temMais ? 'Próximo cartão' : null;

  @override
  void initState() {
    super.initState();
    widget.contexto.controlador?.ligar(this);
    if (_cartas.length <= 1) WidgetsBinding.instance.addPostFrameCallback((_) => widget.contexto.aoMostrarTudo?.call());
  }

  @override
  void didUpdateWidget(PaginaDeCartas old) {
    super.didUpdateWidget(old);
    if (old.contexto.controlador != widget.contexto.controlador) {
      old.contexto.controlador?.soltar(this);
      widget.contexto.controlador?.ligar(this);
    }
  }

  @override
  void dispose() {
    widget.contexto.controlador?.soltar(this);
    super.dispose();
  }

  void _ir(int novo) {
    novo = novo.clamp(0, math.max(0, _cartas.length - 1));
    if (novo == _i) return;
    final a = AmbienteDaLicao.maybeDe(context);
    setState(() {
      _i = novo;
      _dx = 0;
      _arrastando = false;
    });
    a?.sons?.tocar(Efeito.adicionar);
    a?.estado.emitir(EventoDaLicao(widget.pagina.id, 'carta', valores: {'indice': _i}));
    widget.contexto.controlador?.avisar();
    if (!temMais) widget.contexto.aoMostrarTudo?.call();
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
  void mostrarTudo() => _ir(_cartas.length - 1);

  @override
  Widget build(BuildContext context) {
    final p = widget.pagina;
    final c = TemaBlocos.coresDe(context);
    final padrao = lerTexto(p.dados['corCartas']);
    final reduzir = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final corpo = TemaBlocos.tamanhoDe(context);

    Widget deck = LayoutBuilder(builder: (context, k) {
      final alto = math.min(430.0, math.max(300.0, k.maxWidth * 1.1));
      return SizedBox(
        height: alto + 24,
        child: Stack(clipBehavior: Clip.none, children: [
          for (var j = _cartas.length - 1; j >= 0; j--) _carta(context, j, alto, padrao, reduzir, corpo),
        ]),
      );
    });

    final cabeca = [
      if ((lerTexto(p.dados['titulo']) ?? '').isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: DefaultTextStyle.merge(
            style: FonteBloco.titulo.estilo(tamanho: corpo * 1.5, cor: c.tinta, peso: FontWeight.w700, altura: 1.15),
            child: TextoRico(lerTexto(p.dados['titulo'])),
          ),
        ),
    ];
    final rodape = Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Row(children: [
        Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: BotaoDeBloco('‹ Voltar', principal: false, pequeno: true, aoTocar: temAnterior ? () => _ir(_i - 1) : null))),
        Expanded(
          flex: 2,
          child: Text('arraste para o lado', textAlign: TextAlign.center, style: FonteBloco.leitura.estilo(tamanho: corpo * .8, cor: c.suave)),
        ),
        Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: BotaoDeBloco('Próxima ›', pequeno: true, aoTocar: temMais ? () => _ir(_i + 1) : null))),
      ]),
    );

    Widget conteudo = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 440),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [...cabeca, deck, rodape]),
        ),
      ),
    );
    if (p.traco == 'mao' || p.traco == 'limpo') conteudo = TracoDoBloco(mao: p.traco == 'mao', child: conteudo);
    Widget pagina = FundoDaPagina(fundo: p.fundo, cor: p.cor, child: conteudo);
    if (widget.contexto.rolar) {
      final miolo = pagina;
      pagina = LayoutBuilder(
        builder: (context, k) => SingleChildScrollView(
          child: ConstrainedBox(constraints: BoxConstraints(minHeight: k.maxHeight.isFinite ? k.maxHeight : 0), child: miolo),
        ),
      );
    }
    return pagina;
  }

  Widget _carta(BuildContext context, int j, double alto, String? padrao, bool reduzir, double corpo) {
    final r = j - _i; // 0 = da frente; negativo = já passou
    final m = _cartas[j];
    final cor = lerCorCss(lerTexto(m['cor']) ?? padrao ?? '#FFF1B8') ?? const Color(0xFFFFF1B8);
    final frente = r == 0;
    final visivel = r >= 0 && r <= 3;
    final profundidade = math.min(r, 3).clamp(0, 3);
    final tx = frente ? _dx : (r < 0 ? -420.0 : 0.0);
    final ty = r < 0 ? 0.0 : profundidade * 9.0;
    final escala = r < 0 ? 1.0 : 1 - profundidade * .04;
    final giro = frente ? _dx / 900 : (r < 0 ? -.2 : 0.0);
    final dur = reduzir || (frente && _arrastando) ? Duration.zero : const Duration(milliseconds: 340);

    final texto = Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      DefaultTextStyle.merge(
        style: FonteBloco.titulo.estilo(tamanho: corpo * 1.5, cor: const Color(0xFF222222), peso: FontWeight.w700, altura: 1.1),
        child: TextoRico(lerTexto(m['titulo']) ?? ''),
      ),
      const SizedBox(height: 10),
      DefaultTextStyle.merge(
        style: TemaBlocos.leituraDe(context).estilo(tamanho: corpo, cor: const Color(0xFF222222)),
        child: TextoRico(lerTexto(m['texto']) ?? ''),
      ),
    ]);

    Widget cartao = SizedBox(
      height: alto,
      child: Moldura(
        fundo: cor,
        borda: const Color(0x40000000),
        larguraBorda: 1.6,
        raio: 24,
        sombraSuave: true,
        semente: j + 7,
        padding: const EdgeInsets.fromLTRB(22, 26, 22, 24),
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(child: texto),
          Positioned(
            top: -12,
            right: -4,
            child: Text('${j + 1}/${_cartas.length}', style: FonteBloco.titulo.estilo(tamanho: corpo * .85, cor: const Color(0x99222222), peso: FontWeight.w700)),
          ),
        ]),
      ),
    );

    cartao = Semantics(
      container: true,
      label: 'Cartão ${j + 1} de ${_cartas.length}',
      child: cartao,
    );
    if (frente) {
      cartao = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragStart: (_) => setState(() => _arrastando = true),
        onHorizontalDragUpdate: (d) => setState(() => _dx += d.delta.dx),
        onHorizontalDragEnd: (_) {
          final d = _dx;
          setState(() => _arrastando = false);
          if (d < -70 && temMais) {
            _ir(_i + 1);
          } else if (d > 70 && temAnterior) {
            _ir(_i - 1);
          } else {
            setState(() => _dx = 0);
          }
        },
        onHorizontalDragCancel: () => setState(() {
          _arrastando = false;
          _dx = 0;
        }),
        child: cartao,
      );
    }

    return Positioned(
      left: 0,
      right: 0,
      top: 0,
      child: IgnorePointer(
        ignoring: !frente,
        child: AnimatedOpacity(
          duration: dur,
          opacity: visivel ? 1 : 0,
          child: AnimatedContainer(
            duration: dur,
            curve: Curves.easeOutCubic,
            transformAlignment: Alignment.bottomCenter,
            transform: Matrix4.identity()
              ..translateByDouble(tx, ty, 0, 1)
              ..rotateZ(giro)
              ..scaleByDouble(escala, escala, 1, 1),
            child: cartao,
          ),
        ),
      ),
    );
  }
}
