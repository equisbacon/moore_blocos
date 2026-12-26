import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../comum/moldura.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/bloco_view.dart';
import '../../registro/definicao.dart';
import '../../tema/cores_blocos.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';

class DefContainer extends DefinicaoDeBloco {
  const DefContainer();
  @override
  String get tipo => 'container';
  @override
  String get nome => 'Container';
  @override
  String get grupo => 'Layout';
  @override
  String get descricao => 'Agrupa blocos e aplica um visual ao conjunto: fundo, borda, sombra, contorno, giro, deslocamento, entrada animada.';
  @override
  List<String> get camposDeBlocos => const ['blocos'];
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('blocos', TipoDeCampo.blocos, obrigatorio: true, nota: 'qualquer bloco, inclusive outro container'),
        ParametroDeBloco('preset', TipoDeCampo.opcao, padrao: 'card', opcoes: ['card', 'cor', 'borda', 'vidro', 'sistema', 'nenhum']),
        ParametroDeBloco('fonte', TipoDeCampo.opcao, padrao: 'padrao', opcoes: ['padrao', 'sistema', 'mono', 'mao', 'caneta', 'fala', 'serifa']),
        ParametroDeBloco('fundo', TipoDeCampo.cor),
        ParametroDeBloco('borda', TipoDeCampo.objeto, nota: '{cor, largura, estilo: solida|tracejada|pontilhada|dupla|mao, hachura?}'),
        ParametroDeBloco('raio', TipoDeCampo.numero, padrao: 18),
        ParametroDeBloco('padding', TipoDeCampo.numero, padrao: 16),
        ParametroDeBloco('sombra', TipoDeCampo.opcao, opcoes: ['suave', 'dura', 'colada']),
        ParametroDeBloco('contorno', TipoDeCampo.objeto, nota: '{cor, largura, estilo, afastar}: linha por fora da borda'),
        ParametroDeBloco('giro', TipoDeCampo.numero, padrao: 0),
        ParametroDeBloco('deslocar', TipoDeCampo.objeto, nota: '{x, y} em px'),
        ParametroDeBloco('inclinar', TipoDeCampo.objeto, nota: '{x, y} em graus'),
        ParametroDeBloco('escala', TipoDeCampo.numero, padrao: 1),
        ParametroDeBloco('opacidade', TipoDeCampo.numero, padrao: 1),
        ParametroDeBloco('largura', TipoDeCampo.medida),
        ParametroDeBloco('alinhar', TipoDeCampo.opcao, opcoes: ['esquerda', 'centro', 'direita']),
        ParametroDeBloco('direcao', TipoDeCampo.opcao, padrao: 'coluna', opcoes: ['coluna', 'linha']),
        ParametroDeBloco('gap', TipoDeCampo.numero, padrao: 10),
        ParametroDeBloco('entrada', TipoDeCampo.opcao, opcoes: ['subir', 'girar', 'pulsar'], nota: 'anima ao aparecer; toque para repetir'),
        ParametroDeBloco('fita', TipoDeCampo.bool, padrao: false, nota: 'fita adesiva no topo'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => ContainerDeBlocos(bloco: b);
}

class ContainerDeBlocos extends StatelessWidget {
  const ContainerDeBlocos({super.key, required this.bloco});
  final Bloco bloco;

  @override
  Widget build(BuildContext context) {
    final b = bloco;
    final c = TemaBlocos.coresDe(context);
    final preset = lerTexto(b['preset'] ?? b['estilo']) ?? 'card';
    final borda = lerMapa(b['borda']);
    final sistema = preset == 'sistema';
    final fonte = FonteBloco.porNome(lerTexto(b['fonte'])) ?? (sistema ? FonteBloco.sistema : null);

    // Fundo e borda do preset; os campos soltos ganham dele.
    Color? fundo;
    Color? corBorda;
    var larguraBorda = 2.0;
    var estiloBorda = EstiloBorda.solida;
    switch (preset) {
      case 'card':
        fundo = c.cartao;
        corBorda = c.linha;
      case 'cor':
        fundo = c.narracao;
      case 'borda':
        corBorda = c.roxo;
        larguraBorda = 3;
        estiloBorda = EstiloBorda.tracejada;
      case 'vidro':
        fundo = c.cartao.withValues(alpha: .6);
        corBorda = c.linha;
        larguraBorda = 1.5;
      case 'sistema':
        fundo = const Color(0xFF141414);
        corBorda = const Color(0xFF3A3A3A);
    }
    fundo = c.ler(b['fundo']) ?? fundo;
    if (borda.isNotEmpty) {
      corBorda = c.ler(borda['cor']) ?? corBorda ?? c.linha;
      larguraBorda = lerNumero(borda['largura']) ?? larguraBorda;
      if (borda['estilo'] != null) estiloBorda = estiloBordaDe(lerTexto(borda['estilo']));
    }
    final nenhum = preset == 'nenhum';
    final raio = lerNumero(b['raio']) ?? (nenhum ? 0 : 18);
    final padding = lerNumero(b['padding']) ?? (nenhum ? 0 : 16);
    final gap = lerNumero(b['gap']) ?? 10;
    final sombra = lerTexto(b['sombra']);
    final filhos = b.filhos('blocos');
    final linha = lerTexto(b['direcao']) == 'linha';

    Widget miolo = linha
        ? Wrap(spacing: gap, runSpacing: gap, children: [
            for (final f in filhos) ConstrainedBox(constraints: const BoxConstraints(minWidth: 140, maxWidth: 420), child: BlocoView(f)),
          ])
        : ListaDeBlocos(filhos, espaco: gap);

    if (fonte != null) {
      miolo = DefaultTextStyle.merge(style: fonte.estilo(tamanho: (DefaultTextStyle.of(context).style.fontSize ?? 17) / TemaBlocos.leituraDe(context).escala), child: miolo);
    }
    final escuroDentro = fundo != null && fundo.a > .5 && fundo.computeLuminance() < .3 && !c.escuro;
    final claroDentro = fundo != null && fundo.a > .5 && fundo.computeLuminance() > .6 && c.escuro;
    if (escuroDentro || claroDentro) {
      final pal = (escuroDentro ? CoresBlocos.escuroPadrao : CoresBlocos.claro).copiar(fundo: fundo, cartao: fundo);
      final filho = miolo;
      miolo = Builder(builder: (context) => TemaBlocos.trocar(context, cores: pal, child: DefaultTextStyle.merge(style: TextStyle(color: sistema ? const Color(0xFFECECEC) : pal.tinta), child: filho)));
    }

    Widget w = Moldura(
      fundo: fundo,
      borda: corBorda,
      larguraBorda: larguraBorda,
      estilo: estiloBorda,
      raio: raio,
      padding: EdgeInsets.all(padding),
      sombraSuave: sombra == 'suave',
      sombraColada: sombra == 'colada',
      sombraDura: sombra == 'dura' ? c.tinta : null,
      hachura: c.ler(borda['hachura']),
      rascunho: estiloBorda == EstiloBorda.mao ? true : null,
      semente: sementeDe(b.id),
      child: miolo,
    );

    final contorno = lerMapa(b['contorno']);
    if (contorno.isNotEmpty) {
      final afastar = lerNumero(contorno['afastar']) ?? 4;
      final lc = lerNumero(contorno['largura']) ?? 3;
      w = Moldura(
        borda: c.ler(contorno['cor']) ?? c.roxo,
        larguraBorda: lc,
        estilo: estiloBordaDe(lerTexto(contorno['estilo'])),
        raio: raio + afastar + lc / 2,
        padding: EdgeInsets.all(afastar + lc),
        semente: sementeDe(b.id) + 5,
        child: w,
      );
    }
    if (lerBool(b['fita'])) {
      w = Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Stack(clipBehavior: Clip.none, children: [
          w,
          const Positioned(top: -12, left: 0, right: 0, child: Center(child: FitaAdesiva(largura: 84, altura: 24, giro: -3))),
        ]),
      );
    }

    // Transformações: deslocar, giro, inclinar, escala.
    final desl = lerMapa(b['deslocar']);
    final incl = lerMapa(b['inclinar']);
    final giro = lerNumero(b['giro']) ?? 0;
    final escala = lerNumero(b['escala']) ?? 1;
    final dx = lerNumero(desl['x']) ?? 0, dy = lerNumero(desl['y']) ?? 0;
    final ix = lerNumero(incl['x']) ?? 0, iy = lerNumero(incl['y']) ?? 0;
    if (dx != 0 || dy != 0 || giro != 0 || ix != 0 || iy != 0 || escala != 1) {
      final m = Matrix4.translationValues(dx, dy, 0)
        ..rotateZ(giro * math.pi / 180)
        ..multiply(Matrix4.identity()
          ..setEntry(0, 1, math.tan(ix * math.pi / 180))
          ..setEntry(1, 0, math.tan(iy * math.pi / 180)))
        ..scaleByDouble(escala, escala, 1, 1);
      w = Transform(transform: m, alignment: Alignment.center, child: w);
    }
    final op = lerNumero(b['opacidade']);
    if (op != null) w = Opacity(opacity: op.clamp(0, 1).toDouble(), child: w);

    final entrada = lerTexto(b['entrada']);
    if (entrada != null) w = _Entrada(tipo: entrada, child: w);

    final largura = Medida.ler(b['largura']);
    final alinhar = lerTexto(b['alinhar']);
    final al = switch (alinhar) { 'centro' => Alignment.topCenter, 'direita' => Alignment.topRight, _ => Alignment.topLeft };
    if (largura != null) {
      final filho = w;
      w = LayoutBuilder(builder: (context, k) => Align(alignment: al, child: SizedBox(width: math.min(k.maxWidth, largura.emPx(k.maxWidth)), child: filho)));
    }
    return w;
  }
}

/// Entrada animada ao aparecer; tocar repete.
class _Entrada extends StatefulWidget {
  const _Entrada({required this.tipo, required this.child});
  final String tipo;
  final Widget child;

  @override
  State<_Entrada> createState() => _EntradaState();
}

class _EntradaState extends State<_Entrada> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
        _c.value = 1;
      } else {
        _c.forward();
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: () => _c.forward(from: 0),
        child: AnimatedBuilder(
          animation: _c,
          child: widget.child,
          builder: (context, filho) {
            final t = Curves.easeOutCubic.transform(_c.value);
            switch (widget.tipo) {
              case 'girar':
                return Opacity(opacity: t, child: Transform.rotate(angle: (1 - t) * -8 * math.pi / 180, child: Transform.scale(scale: .9 + .1 * t, child: filho)));
              case 'pulsar':
                final s = 1 + .06 * math.sin(_c.value * math.pi);
                return Transform.scale(scale: s, child: filho);
              default:
                return Opacity(opacity: t, child: Transform.translate(offset: Offset(0, 24 * (1 - t)), child: filho));
            }
          },
        ),
      );
}
