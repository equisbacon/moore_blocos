import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/moldura.dart';
import '../../comum/personagens.dart';
import '../../licao/ambiente.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';
import 'balao_hq.dart';
import 'cenarios.dart';

/// Poses do catálogo viram a expressão mais próxima dos PNGs do motor.
String expressaoDaPose(String quem, String? pose) {
  final p = (pose ?? '').toLowerCase();
  const humanos = {
    'lado': 'normal', 'celular': 'normal', 'convencido': 'rindo', 'gritando': 'surpresa', 'apontando': 'pensando',
    'desconfiado': 'desconfiada', 'brabo': 'brava', 'bravo': 'brava', 'triste': 'preocupada', 'surpreso': 'surpresa',
  };
  const gato = {'espiando': 'desconfiado', 'dormindo': 'dormindo', 'brava': 'bravo', 'surpresa': 'surpreso', 'desconfiada': 'desconfiado', 'normal': 'feliz', 'pensando': 'planejando', 'rindo': 'feliz'};
  return (quem.toLowerCase() == 'moore' ? gato[p] : humanos[p]) ?? p;
}

Color _corDe(String quem, BuildContext c) {
  final cores = TemaBlocos.coresDe(c);
  return switch (quem.toLowerCase()) {
    'fernanda' => const Color(0xFFD9577A),
    'matheus' => const Color(0xFFC79200),
    'moore' => const Color(0xFF2E9E62),
    _ => cores.tinta,
  };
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
  String get descricao => 'Quadros com personagens, balões em sequência, onomatopeias e efeitos. Cada quadro descreve cenário, personagens e balões; o bloco calcula balões e caudas.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('quadros', TipoDeCampo.lista, obrigatorio: true, nota: '{cenario, personagens:[{quem, pose, x?, animado?, aoTocar?}], baloes:[{quem, texto, tipo, sairDoQuadro?}], efeitos:[{tipo, texto?}], toque?}'),
        ParametroDeBloco('sequencia', TipoDeCampo.bool, padrao: true, nota: 'balões aparecem um por vez, ao toque'),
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

class Tirinha extends StatelessWidget {
  const Tirinha({super.key, required this.quadros, this.sequencia = true, this.legenda, this.semente = 1});
  final List<Map<String, Object?>> quadros;
  final bool sequencia;
  final String? legenda;
  final int semente;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < quadros.length; i++) ...[
        if (i > 0) const SizedBox(height: 10),
        QuadroDeHQ(dados: quadros[i], sequencia: sequencia, semente: semente + i * 3),
      ],
      if (legenda != null && legenda!.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: TextoRico(legenda, alinhar: TextAlign.center, estilo: FonteBloco.mao.estilo(tamanho: corpo * .85, cor: c.suave)),
        ),
    ]);
  }
}

class _Pers {
  _Pers(Map<String, Object?> m, int i, int n)
      : quem = lerTexto(m['quem']) ?? 'moore',
        pose = lerTexto(m['pose']),
        aoTocar = lerTexto(m['aoTocar']),
        animado = lerTexto(m['animado']),
        x = lerNumero(m['x']) ?? (n == 1 ? .5 : .24 + .52 * i / (n - 1));
  final String quem;
  final String? pose, aoTocar, animado;
  final double x;
}

class QuadroDeHQ extends StatefulWidget {
  const QuadroDeHQ({super.key, required this.dados, this.sequencia = true, this.semente = 1});
  final Map<String, Object?> dados;
  final bool sequencia;
  final int semente;

  @override
  State<QuadroDeHQ> createState() => _QuadroDeHQState();
}

class _QuadroDeHQState extends State<QuadroDeHQ> with SingleTickerProviderStateMixin {
  late final List<_Pers> _pers;
  late final List<Map<String, Object?>> _baloes, _efeitos;
  late final bool _toque;
  late int _mostra;
  bool _tocado = false;
  late final AnimationController _respira = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));

  @override
  void initState() {
    super.initState();
    final p = lerLista(widget.dados['personagens']).map(lerMapa).toList();
    _pers = [for (var i = 0; i < p.length; i++) _Pers(p[i], i, p.length)];
    _baloes = lerLista(widget.dados['baloes']).map(lerMapa).toList();
    _efeitos = lerLista(widget.dados['efeitos']).map(lerMapa).toList();
    _toque = lerBool(widget.dados['toque']);
    _mostra = _toque ? 0 : (widget.sequencia ? math.min(1, _baloes.length) : _baloes.length);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduz = MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (_pers.any((p) => p.animado == 'respirar') && !reduz && TickerMode.valuesOf(context).enabled) {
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

  bool get _temMais => _mostra < _baloes.length || (_toque && !_tocado);

  void _tocar() {
    if (!_temMais) return;
    AmbienteDaLicao.tocar(context, Efeito.pegar);
    setState(() {
      _tocado = true;
      if (_mostra < _baloes.length) _mostra++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final nome = lerTexto(widget.dados['cenario']) ?? 'neutro';
    final proporcao = lerNumero(widget.dados['proporcao']) ?? 1.35;
    final alvoDe = {for (final p in _pers) p.quem: p.x};
    return LayoutBuilder(builder: (context, caixa) {
      final w = caixa.maxWidth;
      final larguraP = math.min(w * (_pers.length > 2 ? .26 : .34), 150.0);
      return Semantics(
        button: _temMais,
        hint: _temMais ? 'Toque para continuar' : null,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _tocar,
          child: Moldura(
            fundo: c.cartao,
            borda: c.tinta,
            larguraBorda: 2.4,
            raio: 8,
            semente: widget.semente,
            sombraDura: c.tinta.withValues(alpha: .16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: w / proporcao),
                child: Stack(children: [
                  Positioned.fill(child: CenarioHQ(nome: nome, escuro: c.escuro)),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                    child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                      for (var i = 0; i < _mostra && i < _baloes.length; i++) _balao(i, alvoDe, w, corpo, c),
                      const SizedBox(height: 4),
                      _linhaDePersonagens(larguraP, w),
                    ]),
                  ),
                  for (var i = 0; i < _efeitos.length; i++) _efeito(i, w, c),
                  if (_temMais)
                    Positioned(
                      right: 8,
                      top: 6,
                      child: Text('toque ›', style: FonteBloco.mao.estilo(tamanho: corpo * .72, cor: c.suave)),
                    ),
                ]),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _balao(int i, Map<String, double> alvoDe, double w, double corpo, dynamic c) {
    final b = _baloes[i];
    final quem = lerTexto(b['quem']) ?? '';
    final tipo = lerTexto(b['tipo']) ?? 'fala';
    final sai = lerBool(b['sairDoQuadro']);
    final x = alvoDe[quem] ?? .5;
    final cor = _corDe(quem, context);
    // Balões alternam de lado para a conversa ler da esquerda para a direita.
    final recuo = tipo == 'narracao' ? 0.0 : (x - .5) * w * .22;
    Widget balao = Padding(
      padding: EdgeInsets.only(left: math.max(0, recuo) + 4, right: math.max(0, -recuo) + 4, bottom: 4),
      child: Align(
        alignment: tipo == 'narracao' ? Alignment.centerLeft : Alignment(((x - .5) * 1.1).clamp(-.9, .9), 0),
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: w * .8),
          child: BalaoHQ(texto: lerTexto(b['texto']) ?? '', tipo: tipo, alvo: (.5 + (x - .5) * 1.6).clamp(.15, .85), cor: cor),
        ),
      ),
    );
    if (sai) balao = Transform.translate(offset: Offset(x > .5 ? 14 : -14, -2), child: Transform.scale(scale: 1.05, child: balao));
    return TweenAnimationBuilder<double>(
      key: ValueKey('b$i'),
      tween: Tween(begin: _toque || widget.sequencia ? 0 : 1, end: 1),
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      builder: (context, v, child) => Opacity(opacity: v.clamp(0, 1), child: Transform.scale(scale: .85 + .15 * v, child: child)),
      child: balao,
    );
  }

  Widget _linhaDePersonagens(double largura, double w) {
    final espaco = w - 20;
    return SizedBox(
      height: largura * 1.02,
      child: Stack(clipBehavior: Clip.none, children: [
        for (final p in _pers)
          Positioned(
            left: (p.x * espaco - largura / 2).clamp(-largura * .15, math.max(-largura * .15, espaco - largura * .85)),
            bottom: 0,
            width: largura,
            child: AnimatedBuilder(
              animation: _respira,
              builder: (context, filho) => Transform.scale(
                alignment: Alignment.bottomCenter,
                scale: p.animado == 'respirar' ? 1 + .035 * Curves.easeInOut.transform(_respira.value) : 1,
                child: filho,
              ),
              child: ImagemDoPersonagem(
                quem: p.quem,
                expressao: expressaoDaPose(p.quem, _tocado && p.aoTocar != null ? p.aoTocar : p.pose),
                largura: largura,
              ),
            ),
          ),
      ]),
    );
  }

  Widget _efeito(int i, double w, dynamic c) {
    final e = _efeitos[i];
    final tipo = lerTexto(e['tipo']) ?? 'ono';
    final texto = lerTexto(e['texto']);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final lado = i.isEven ? 1.0 : -1.0;
    switch (tipo) {
      case 'ono':
        return Positioned(
          right: lado > 0 ? 14 : null,
          left: lado < 0 ? 14 : null,
          bottom: w * .30,
          child: Transform.rotate(
            angle: -.18 * lado,
            child: Text(texto ?? 'POW!', style: FonteBloco.hq.estilo(tamanho: corpo * 2.1, cor: const Color(0xFFE5484D)).copyWith(shadows: const [Shadow(color: Color(0xFFFFFFFF), blurRadius: 0, offset: Offset(2, 2))])),
          ),
        );
      case 'zz':
        return Positioned(
          right: w * .22,
          bottom: w * .36,
          child: Text(texto ?? 'z Z z', style: FonteBloco.hq.estilo(tamanho: corpo * 1.5, cor: const Color(0xFF6C5CE7))),
        );
      case 'exclamacao':
      case 'interrogacao':
        return Positioned(
          left: w * .5,
          bottom: w * .45,
          child: Text(tipo == 'exclamacao' ? '!' : '?', style: FonteBloco.hq.estilo(tamanho: corpo * 3, cor: const Color(0xFFE5484D))),
        );
      case 'suor':
        return Positioned(
          left: w * .22,
          bottom: w * .36,
          child: CustomPaint(size: const Size(14, 22), painter: _PintorDeGota()),
        );
      case 'brilho':
        return Positioned(
          right: w * .16,
          bottom: w * .4,
          child: CustomPaint(size: const Size(26, 26), painter: _PintorDeBrilho()),
        );
    }
    return const SizedBox.shrink();
  }
}

class _PintorDeGota extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final p = Path()
      ..moveTo(s.width / 2, 0)
      ..quadraticBezierTo(s.width * 1.1, s.height * .6, s.width / 2, s.height)
      ..quadraticBezierTo(-s.width * .1, s.height * .6, s.width / 2, 0);
    canvas.drawPath(p, Paint()..color = const Color(0xFF7FC8F8));
    canvas.drawPath(p, Paint()..color = const Color(0xFF2E7DB8)..style = PaintingStyle.stroke..strokeWidth = 1.6);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}

class _PintorDeBrilho extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final p = Path();
    for (var i = 0; i < 8; i++) {
      final r = i.isEven ? s.width / 2 : s.width / 7;
      final a = i * math.pi / 4 - math.pi / 2;
      final q = Offset(c.dx + math.cos(a) * r, c.dy + math.sin(a) * r);
      i == 0 ? p.moveTo(q.dx, q.dy) : p.lineTo(q.dx, q.dy);
    }
    p.close();
    canvas.drawPath(p, Paint()..color = const Color(0xFFFFD24A));
    canvas.drawPath(p, Paint()..color = const Color(0xFFB88A00)..style = PaintingStyle.stroke..strokeWidth = 1.4);
  }

  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}
