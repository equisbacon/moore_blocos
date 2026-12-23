import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/moldura.dart' show sementeDe;
import '../../comum/rascunho.dart';
import '../../licao/ambiente.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';
import 'balao_layout.dart';
import 'cenarios.dart';
import 'efeitos_hq.dart';
import 'poses.dart';

export 'balao_layout.dart' show tiposDeBalao;

/// Poses do catálogo viram a expressão mais próxima dos PNGs de rosto do motor
/// (usado onde só há o rosto, como o personagem interativo de largura pequena).
String expressaoDaPose(String quem, String? pose) {
  final p = (pose ?? '').toLowerCase();
  const humanos = {
    'lado': 'normal', 'celular': 'normal', 'convencido': 'rindo', 'gritando': 'surpresa', 'apontando': 'pensando',
    'desconfiado': 'desconfiada', 'brabo': 'brava', 'bravo': 'brava', 'triste': 'preocupada', 'surpreso': 'surpresa',
  };
  const gato = {'espiando': 'desconfiado', 'dormindo': 'dormindo', 'brava': 'bravo', 'surpresa': 'surpreso', 'desconfiada': 'desconfiado', 'normal': 'feliz', 'pensando': 'planejando', 'rindo': 'feliz'};
  return (quem.toLowerCase() == 'moore' ? gato[p] : humanos[p]) ?? p;
}

class DefTirinha extends DefinicaoDeBloco {
  const DefTirinha();
  @override
  String get tipo => 'tirinha';
  @override
  String get nome => 'Tirinha';
  @override
  String get grupo => 'Quadrinhos e personagens';
  @override
  String get descricao =>
      'Quadros com personagens de corpo inteiro, balões em sequência, onomatopeias e efeitos. Cada quadro descreve cenário, personagens e balões; o bloco calcula o tamanho dos balões, as caudas e a altura do quadro.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('quadros', TipoDeCampo.lista, obrigatorio: true,
            nota: '{cenario, variante?, personagens:[{quem, pose, x?, escala?, espelhar?, animado?, aoTocar?}], baloes:[{quem, texto, tipo, sairDoQuadro?}], efeitos:[{tipo, texto?, quem?, x?, y?}], toque?}'),
        ParametroDeBloco('sequencia', TipoDeCampo.bool, padrao: true, nota: 'balões aparecem um por vez, ao toque, atravessando os quadros'),
        ParametroDeBloco('legenda', TipoDeCampo.texto),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => Tirinha(
        quadros: [for (final q in lerLista(b['quadros'])) lerMapa(q)],
        sequencia: lerBool(b['sequencia'], true),
        legenda: lerTexto(b['legenda']),
        semente: sementeDe(b.id),
      );
}

class AtorDoQuadro {
  AtorDoQuadro(Map<String, Object?> m, int i, int n)
      : quem = (lerTexto(m['quem']) ?? 'moore').toLowerCase(),
        pose = lerTexto(m['pose']),
        aoTocar = lerTexto(m['aoTocar']),
        animado = lerTexto(m['animado']),
        espelhar = lerBool(m['espelhar']),
        dy = lerNumero(m['dy']) ?? 0,
        escalaPedida = lerNumero(m['escala']),
        x = _posicao(lerNumero(m['x']), i, n);

  final String quem;
  final String? pose, aoTocar, animado;
  final bool espelhar;
  final double dy, x;
  final double? escalaPedida;

  static double _posicao(double? v, int i, int n) {
    if (v != null) return v <= 1.5 ? v * larguraDoQuadro : v;
    if (n == 1) return larguraDoQuadro * .5;
    if (n == 2) return larguraDoQuadro * (i == 0 ? .27 : .73);
    return larguraDoQuadro * (.2 + .6 * i / (n - 1));
  }

  String? chave(bool tocado) => chaveDaPose(quem, tocado && aoTocar != null ? aoTocar : pose);

  GeoDoAtor? geo(double h, bool tocado) {
    final k = chave(tocado);
    if (k == null) return null;
    return geoDoAtor(k, x, h, escala: escalaPedida, dy: dy, espelhar: espelhar);
  }
}

/// Tudo que se sabe de um quadro antes de desenhar: personagens, balões
/// medidos e a altura de que ele precisa.
class PlanoDoQuadro {
  const PlanoDoQuadro._(this.dados, this.atores, this.efeitos, this.layout, this.altura, this.cenario, this.variante, this.toque);

  factory PlanoDoQuadro.de(Map<String, Object?> dados) {
    final p = lerLista(dados['personagens']).map(lerMapa).toList();
    final atores = [for (var i = 0; i < p.length; i++) AtorDoQuadro(p[i], i, p.length)];
    final baloes = <BalaoDoQuadro>[];
    for (final b in lerLista(dados['baloes']).map(lerMapa)) {
      final quem = (lerTexto(b['quem']) ?? '').toLowerCase();
      final texto = _limpar(lerTexto(b['texto']) ?? '');
      if (texto.isEmpty) continue;
      final bx = lerNumero(b['x']);
      baloes.add(BalaoDoQuadro(
        quem: quem,
        texto: texto,
        tipo: tipoDeBalao(lerTexto(b['tipo']), pensa: quem == 'moore'),
        sai: lerBool(b['sairDoQuadro']),
        bx: bx == null ? null : (bx <= 1.5 ? bx * larguraDoQuadro : bx),
        maxW: lerNumero(b['larguraMax']),
      ));
    }
    Offset? topoDe(String quem) {
      for (final a in atores) {
        if (a.quem == quem) return a.geo(1000, false)?.topo;
      }
      return null;
    }

    final layout = calcularBaloes(baloes, topoDe);
    var precisa = layout.altura;
    for (final a in atores) {
      final g = a.geo(1000, false);
      if (g != null) precisa = math.max(precisa, 1000 - g.topo.dy + 12);
    }
    final prop = lerNumero(dados['proporcao']);
    final minimo = lerNumero(dados['altura']) ?? (prop != null && prop > 0 ? larguraDoQuadro / prop : 206.0);
    return PlanoDoQuadro._(dados, atores, [for (final e in lerLista(dados['efeitos'])) lerMapa(e)], layout, math.max(minimo, precisa), lerTexto(dados['cenario']) ?? 'neutro', (lerNumero(dados['variante']) ?? lerNumero(dados['v']) ?? 0).round(), lerBool(dados['toque']));
  }

  static String _limpar(String s) => s.replaceAll(RegExp(r'<[^>]*>'), '').replaceAll('&nbsp;', ' ').replaceAll('&amp;', '&').trim();

  final Map<String, Object?> dados;
  final List<AtorDoQuadro> atores;
  final List<Map<String, Object?>> efeitos;
  final LayoutDosBaloes layout;

  /// Altura mínima do quadro, em unidades.
  final double altura;
  final String cenario;
  final int variante;
  final bool toque;

  int get baloesTotal => layout.itens.length;

  Offset _posicaoDoOno(Offset topo, int i, double h) {
    // Ao lado da cabeça de quem faz o barulho, do lado de fora do quadro.
    final dir = topo.dx < larguraDoQuadro / 2 ? -1.0 : 1.0;
    final lado = i.isEven ? dir : -dir;
    return Offset((topo.dx + lado * 58).clamp(34.0, larguraDoQuadro - 34), math.min(h - 70, topo.dy + 34));
  }

  List<EfeitoPosto> efeitosPostos(double h, bool tocado) {
    final saida = <EfeitoPosto>[];
    for (var i = 0; i < efeitos.length; i++) {
      final e = efeitos[i];
      final tipo = lerTexto(e['tipo']) ?? 'ono';
      final quem = (lerTexto(e['quem']) ?? '').toLowerCase();
      AtorDoQuadro? ref;
      for (final a in atores) {
        if (a.quem == quem) ref = a;
      }
      ref ??= atores.isEmpty ? null : atores.first;
      final topo = ref?.geo(h, tocado)?.topo ?? Offset(larguraDoQuadro / 2, h * .4);
      final fx = lerNumero(e['x']), fy = lerNumero(e['y']);
      var pos = switch (tipo) {
        'ono' => _posicaoDoOno(topo, i, h),
        'zz' => topo + const Offset(24, 6),
        'suor' => topo + const Offset(-26, 24),
        'brilho' => topo + const Offset(28, 12),
        'exclamacao' || 'interrogacao' => topo + const Offset(38, 26),
        'raios' => topo + const Offset(0, 34),
        'vibra' => topo + const Offset(0, 34),
        _ => topo,
      };
      if (fx != null) pos = Offset(fx <= 1.5 ? fx * larguraDoQuadro : fx, pos.dy);
      if (fy != null) pos = Offset(pos.dx, fy <= 1.5 ? fy * h : fy);
      saida.add(EfeitoPosto(tipo, pos.dx, pos.dy, texto: lerTexto(e['texto']), tam: lerNumero(e['tamanho']) ?? 1, giro: lerNumero(e['giro']) ?? (tipo == 'ono' ? (i.isEven ? -8 : 8) : 0)));
    }
    return saida;
  }
}

/// Uma tirinha: vários quadros lado a lado quando cabem, empilhados no celular.
/// Os balões aparecem um por vez ao toque, atravessando os quadros.
class Tirinha extends StatefulWidget {
  const Tirinha({super.key, required this.quadros, this.sequencia = true, this.legenda, this.semente = 1});
  final List<Map<String, Object?>> quadros;
  final bool sequencia;
  final String? legenda;
  final int semente;

  @override
  State<Tirinha> createState() => _TirinhaState();
}

class _TirinhaState extends State<Tirinha> with SingleTickerProviderStateMixin {
  int? _mostra;
  bool _tocado = false;
  int _total = 0;
  bool _temToque = false;
  late final AnimationController _respira = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduz = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    final respira = widget.quadros.any((q) => lerLista(q['personagens']).any((p) => lerMapa(p)['animado'] == 'respirar'));
    if (respira && !reduz && TickerMode.valuesOf(context).enabled) {
      if (!_respira.isAnimating) _respira.repeat(reverse: true);
    } else {
      _respira.stop();
    }
  }

  @override
  void dispose() {
    _respira.dispose();
    super.dispose();
  }

  bool get _temMais => (_mostra ?? 0) < _total || (_temToque && !_tocado);

  void _tocar() {
    if (!_temMais) return;
    AmbienteDaLicao.tocar(context, Efeito.pegar);
    setState(() {
      _tocado = true;
      if ((_mostra ?? 0) < _total) _mostra = (_mostra ?? 0) + 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final planos = [for (final q in widget.quadros) PlanoDoQuadro.de(q)];
    _total = planos.fold(0, (s, p) => s + p.baloesTotal);
    _temToque = planos.any((p) => p.toque);
    _mostra ??= _temToque ? 0 : (widget.sequencia ? math.min(1, _total) : _total);
    final mostra = _mostra!;
    const vao = 12.0;
    return Semantics(
      button: _temMais,
      hint: _temMais ? 'Toque para continuar' : null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _tocar,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          LayoutBuilder(builder: (context, caixa) {
            final w = caixa.maxWidth;
            final n = planos.length;
            final cols = n == 0 ? 1 : math.max(1, math.min(n, ((w + vao) / (larguraDoQuadro + vao)).floor()));
            final larg = math.min((w - vao * (cols - 1)) / cols, 340.0);
            final offsets = <int>[];
            var off = 0;
            for (final p in planos) {
              offsets.add(off);
              off += p.baloesTotal;
            }
            var idDica = planos.indexWhere((p) => offsets[planos.indexOf(p)] + p.baloesTotal > mostra);
            if (idDica < 0 && _temToque && !_tocado) idDica = math.max(0, planos.indexWhere((p) => p.toque));
            if (!_temMais) idDica = -1;
            final linhas = <Widget>[];
            for (var ini = 0; ini < n; ini += cols) {
              final fim = math.min(n, ini + cols);
              final h = planos.sublist(ini, fim).map((p) => p.altura).fold(0.0, math.max);
              final saidas = planos.sublist(ini, fim).any((p) => p.layout.temSaida);
              linhas.add(Padding(
                padding: EdgeInsets.only(top: linhas.isEmpty ? (saidas ? 18 : 0) : vao + (saidas ? 18 : 0)),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (var i = ini; i < fim; i++) ...[
                    if (i > ini) const SizedBox(width: vao),
                    QuadroDeHQ(
                      dados: widget.quadros[i],
                      plano: planos[i],
                      largura: larg,
                      altura: h,
                      visiveis: (mostra - offsets[i]).clamp(0, planos[i].baloesTotal),
                      tocado: _tocado,
                      respira: _respira,
                      dica: i == idDica,
                      escuro: c.escuro,
                      semente: widget.semente + i * 3,
                      cor: c.tinta,
                      sombra: c.tinta.withValues(alpha: .16),
                    ),
                  ],
                ]),
              ));
            }
            return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: linhas);
          }),
          if (widget.legenda != null && widget.legenda!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextoRico(widget.legenda, alinhar: TextAlign.center, estilo: FonteBloco.mao.estilo(tamanho: corpo * .85, cor: c.suave)),
            ),
        ]),
      ),
    );
  }
}

/// Um quadro da tirinha. Sozinho, calcula o próprio tamanho; dentro de
/// [Tirinha] recebe a altura comum da linha e quantos balões já apareceram.
class QuadroDeHQ extends StatelessWidget {
  const QuadroDeHQ({
    super.key,
    required this.dados,
    this.plano,
    this.largura,
    this.altura,
    this.visiveis,
    this.tocado = false,
    this.respira,
    this.dica = false,
    this.escuro = false,
    this.semente = 1,
    this.cor,
    this.sombra,
  });

  final Map<String, Object?> dados;
  final PlanoDoQuadro? plano;
  final double? largura, altura;
  final int? visiveis;
  final bool tocado, dica, escuro;
  final Animation<double>? respira;
  final int semente;
  final Color? cor, sombra;

  @override
  Widget build(BuildContext context) {
    final p = plano ?? PlanoDoQuadro.de(dados);
    final c = TemaBlocos.coresDe(context);
    final tinta = cor ?? c.tinta;
    final h = math.max(altura ?? 0, p.altura);
    final vis = visiveis ?? p.baloesTotal;
    final geos = <(AtorDoQuadro, GeoDoAtor)>[
      for (final a in p.atores)
        if (a.geo(h, tocado) case final g?) (a, g),
    ];
    final cena = SizedBox(
      width: larguraDoQuadro,
      height: h,
      child: Stack(clipBehavior: Clip.none, children: [
        Positioned.fill(child: CustomPaint(painter: _PintorDaSombra(sombra ?? tinta.withValues(alpha: .16)))),
        Positioned.fill(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Stack(children: [
              Positioned.fill(child: CenarioHQ(nome: p.cenario, escuro: escuro, altura: h, variante: p.variante, semente: semente)),
              for (final (a, g) in geos)
                Positioned(
                  left: g.caixa.left,
                  top: g.caixa.top,
                  width: g.caixa.width,
                  height: g.caixa.height,
                  child: respira != null && a.animado == 'respirar'
                      ? AnimatedBuilder(
                          animation: respira!,
                          builder: (context, filho) => Transform.scale(alignment: Alignment.bottomCenter, scale: 1 + .035 * Curves.easeInOut.transform(respira!.value), child: filho),
                          child: CorpoDeHQ(chave: a.chave(tocado)!, espelhar: a.espelhar),
                        )
                      : CorpoDeHQ(chave: a.chave(tocado)!, espelhar: a.espelhar),
                ),
              Positioned.fill(child: CustomPaint(painter: PintorDeEfeitos(p.efeitosPostos(h, tocado)))),
            ]),
          ),
        ),
        Positioned.fill(child: CustomPaint(painter: _PintorDaBorda(tinta, semente))),
        for (var i = 0; i < p.layout.itens.length && i < vis; i++)
          Positioned.fill(
            child: _BalaoQueEntra(
              key: ValueKey('b$i'),
              animar: visiveis != null,
              centro: p.layout.itens[i].narracao ? Offset(p.layout.itens[i].nx + p.layout.itens[i].nw / 2, p.layout.itens[i].ny + p.layout.itens[i].nh / 2) : Offset(p.layout.itens[i].cx, h - p.layout.itens[i].subida),
              child: CustomPaint(painter: PintorDeBalaoDoQuadro(p.layout.itens[i], h, semente + i * 5)),
            ),
          ),
        if (dica)
          Positioned(
            right: 8,
            bottom: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(color: const Color(0xFF222222), borderRadius: BorderRadius.circular(10)),
              child: Text('toque aqui', style: FonteBloco.titulo.estilo(tamanho: 9.5, cor: const Color(0xFFFFFFFF), peso: FontWeight.w700)),
            ),
          ),
      ]),
    );
    final l = largura;
    final cheio = FittedBox(fit: BoxFit.fitWidth, alignment: Alignment.topCenter, child: cena);
    final semantica = [for (final b in p.layout.itens.take(vis)) '${b.narracao ? 'Narração' : b.quem.isEmpty ? '' : '${b.quem[0].toUpperCase()}${b.quem.substring(1)} ${b.tipo == 'pensamento' ? 'pensa' : 'diz'}'}: ${b.texto}'].join(' ');
    final corpo = Semantics(container: true, label: semantica.isEmpty ? 'Quadro' : 'Quadro. $semantica', child: ExcludeSemantics(child: cheio));
    if (l == null) {
      return AspectRatio(aspectRatio: larguraDoQuadro / h, child: corpo);
    }
    return SizedBox(width: l, height: l * h / larguraDoQuadro + 4, child: corpo);
  }
}

class _BalaoQueEntra extends StatelessWidget {
  const _BalaoQueEntra({super.key, required this.child, required this.centro, required this.animar});
  final Widget child;
  final Offset centro;
  final bool animar;

  @override
  Widget build(BuildContext context) {
    if (!animar) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutBack,
      builder: (context, v, filho) => Opacity(
        opacity: v.clamp(0.0, 1.0),
        child: Transform(
          transform: Matrix4.identity()
            ..translateByDouble(centro.dx, centro.dy, 0, 1)
            ..scaleByDouble(.8 + .2 * v, .8 + .2 * v, 1, 1)
            ..translateByDouble(-centro.dx, -centro.dy, 0, 1),
          child: filho,
        ),
      ),
      child: child,
    );
  }
}

class _PintorDaSombra extends CustomPainter {
  _PintorDaSombra(this.cor);
  final Color cor;

  @override
  void paint(Canvas canvas, Size s) {
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(3, 3.5, s.width - 3, s.height - 3), const Radius.circular(16)), Paint()..color = cor);
  }

  @override
  bool shouldRepaint(_PintorDaSombra o) => o.cor != cor;
}

class _PintorDaBorda extends CustomPainter {
  _PintorDaBorda(this.cor, this.semente);
  final Color cor;
  final int semente;

  @override
  void paint(Canvas canvas, Size s) {
    final r = Path()..addRRect(RRect.fromRectAndRadius(Rect.fromLTWH(1.5, 1.5, s.width - 3, s.height - 3), const Radius.circular(15)));
    desenharRascunho(canvas, r, tinta: cor, largura: 3, semente: semente, amp: 1);
  }

  @override
  bool shouldRepaint(_PintorDaBorda o) => o.cor != cor || o.semente != semente;
}
