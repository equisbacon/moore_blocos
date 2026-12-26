import 'dart:math' as math;

import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/arquivos.dart';
import '../../comum/icones.dart';
import '../../comum/moldura.dart';
import '../../comum/rascunho.dart' show tracejar;
import '../../licao/ambiente.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/cores_blocos.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';
import '../midia/imagem.dart' show ImagemReservada;
import 'modo.dart';

Color _borda(CoresBlocos? c, bool? ok, Color neutra) => ok == null ? neutra : (ok ? c!.okBorda : c!.vermelho);

// ----------------------------------------------------------------- ordenar

class ModoOrdenar extends ModoDePergunta {
  const ModoOrdenar();
  @override
  String get modo => 'ordenar';
  @override
  String get nome => 'Colocar em ordem';
  @override
  String get descricao => 'Arraste cada linha para pôr em ordem: as outras abrem espaço onde ela vai cair. As setas ao lado de cada item também movem.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('itens', TipoDeCampo.lista, obrigatorio: true, nota: 'texto[] na ordem correta'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _Ordenar(d: d, c: c);
}

class _Ordenar extends StatefulWidget {
  const _Ordenar({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_Ordenar> createState() => _OrdenarState();
}

class _OrdenarState extends State<_Ordenar> with SingleTickerProviderStateMixin {
  late final List<String> _itens = [for (final i in lerLista(widget.d['itens'])) lerTexto(i) ?? ''];
  late List<int> _ordem; // posição -> índice original
  List<bool>? _res;
  late final List<GlobalKey> _chaves = [for (var i = 0; i < _itens.length; i++) GlobalKey()];
  final _pilha = GlobalKey();

  // Arrasto: a linha pega sai do fluxo e acompanha o dedo; as outras escorregam
  // para abrir o espaço onde ela vai cair.
  late final AnimationController _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 170));
  int? _de; // posição da linha pega
  int _alvo = 0; // posição onde ela cairia agora
  double _y0 = 0, _dy = 0, _dyAoSoltar = 0, _dyDoEspaco = 0;
  bool _soltando = false;
  List<double> _topos = const [], _alturas = const [];

  @override
  void initState() {
    super.initState();
    final n = _itens.length;
    final salvo = [for (final i in lerLista(widget.c.salvo?['estado'])) ?lerInteiro(i)];
    var base = embaralhar([for (var i = 0; i < n; i++) i], widget.d.semente);
    // Garante que a ordem inicial não seja a resposta.
    if (n > 1 && [for (var i = 0; i < n; i++) base[i] == i].every((x) => x)) base = [...base.skip(1), base.first];
    _ordem = salvo.length == n ? salvo : base;
    widget.c.verificar = _verificar;
    widget.c.revelar = () => setState(() => _ordem = [for (var i = 0; i < n; i++) i]);
    widget.c.addListener(_recarrega);
    _anim.addListener(() => setState(() {}));
    _anim.addStatusListener((s) {
      if (s == AnimationStatus.dismissed && _soltando) _termina();
    });
  }

  void _recarrega() => setState(() {});

  @override
  void dispose() {
    widget.c.removeListener(_recarrega);
    _anim.dispose();
    super.dispose();
  }

  void _mover(int de, int para) {
    if (widget.c.travado || para < 0 || para >= _ordem.length) return;
    AmbienteDaLicao.tocar(context, Efeito.passo);
    setState(() {
      final x = _ordem.removeAt(de);
      _ordem.insert(para, x);
      _res = null;
    });
  }

  void _pega(int pos, DragStartDetails d) {
    if (widget.c.travado || _de != null) return;
    final pilha = _pilha.currentContext?.findRenderObject() as RenderBox?;
    if (pilha == null || !pilha.attached) return;
    final topos = <double>[], alturas = <double>[];
    for (final idx in _ordem) {
      final rb = _chaves[idx].currentContext?.findRenderObject() as RenderBox?;
      if (rb == null || !rb.attached) return;
      topos.add(rb.localToGlobal(Offset.zero, ancestor: pilha).dy);
      alturas.add(rb.size.height);
    }
    AmbienteDaLicao.tocar(context, Efeito.pegar);
    setState(() {
      _topos = topos;
      _alturas = alturas;
      _de = pos;
      _alvo = pos;
      _y0 = d.globalPosition.dy;
      _dy = 0;
      _soltando = false;
    });
    _anim.forward(from: 0);
  }

  void _arrasta(DragUpdateDetails d) {
    final de = _de;
    if (de == null || _soltando) return;
    final fim = _topos.last + _alturas.last;
    final dy = (d.globalPosition.dy - _y0).clamp(-_topos[de], math.max(0.0, fim - _topos[de] - _alturas[de])).toDouble();
    // Passa por uma linha quando a borda da pega que vai na frente cruza o centro dela.
    final topo = _topos[de] + dy, base = topo + _alturas[de] - 8;
    double centro(int p) => _topos[p] + (_alturas[p] - 8) / 2;
    var alvo = de;
    for (var p = de + 1; p < _ordem.length; p++) {
      if (base > centro(p)) alvo = p;
    }
    for (var p = de - 1; p >= 0; p--) {
      if (topo < centro(p)) alvo = p;
    }
    if (alvo != _alvo) AmbienteDaLicao.tocar(context, Efeito.passo);
    setState(() {
      _dy = dy;
      _alvo = alvo;
    });
  }

  /// Topo do espaço aberto para a linha pega, no sistema da pilha.
  double _topoDoEspaco(int de, int alvo) => alvo > de ? _topos[alvo] + _alturas[alvo] - _alturas[de] : (alvo < de ? _topos[alvo] : _topos[de]);

  void _solta() {
    final de = _de;
    if (de == null || _soltando) return;
    _dyDoEspaco = _topoDoEspaco(de, _alvo) - _topos[de];
    _dyAoSoltar = _dy;
    _soltando = true;
    _anim.reverse();
  }

  void _termina() {
    final de = _de;
    if (de == null || !mounted) return;
    final alvo = _alvo;
    if (alvo != de) AmbienteDaLicao.tocar(context, Efeito.encaixar);
    setState(() {
      if (alvo != de) {
        final x = _ordem.removeAt(de);
        _ordem.insert(alvo, x);
        _res = null;
      }
      _de = null;
      _soltando = false;
      _dy = 0;
    });
  }

  ResultadoDaPergunta _verificar() {
    final res = [for (var i = 0; i < _ordem.length; i++) _ordem[i] == i];
    final n = res.where((x) => x).length;
    setState(() => _res = res);
    return ResultadoDaPergunta(ok: n == res.length, msg: '$n de ${res.length} na posição certa.', valor: [for (final i in _ordem) _itens[i]].join(' > '), estado: _ordem);
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    Widget seta(bool cima, VoidCallback? aoTocar, String rotulo) => Semantics(
          button: true,
          label: rotulo,
          child: GestureDetector(
            key: ValueKey(cima ? 'subir' : 'descer'),
            onTap: aoTocar,
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 32,
              height: 44,
              child: Center(
                child: Transform.rotate(angle: cima ? 3.14159 : 0, child: IconeDesenhado(TipoDeIcone.chevron, cor: aoTocar == null ? c.linha : c.roxoTexto, tamanho: corpo * 1.15)),
              ),
            ),
          ),
        );

    Widget cartao(int pos, {bool comSetas = true, int? numero}) {
      final r = _res?[pos];
      return Moldura(
        fundo: r == null ? c.cartao : (r ? c.ok : c.ruim),
        borda: _borda(c, r, c.linha),
        larguraBorda: r == null ? 1.6 : 2.4,
        raio: 14,
        semente: widget.d.semente + _ordem[pos],
        padding: const EdgeInsets.fromLTRB(10, 2, 2, 2),
        child: Row(children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: c.roxo.withValues(alpha: .14)),
            child: Text('${numero ?? pos + 1}', style: FonteBloco.titulo.estilo(tamanho: corpo * .8, cor: c.roxoTexto, peso: FontWeight.w700, altura: 1)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: TextoRico(_itens[_ordem[pos]]))),
          if (!widget.c.travado && comSetas) ...[
            seta(true, pos == 0 ? null : () => _mover(pos, pos - 1), 'subir'),
            seta(false, pos == _ordem.length - 1 ? null : () => _mover(pos, pos + 1), 'descer'),
          ],
          if (!widget.c.travado) SizedBox(width: 38, height: 44, child: Center(child: IconeDesenhado(TipoDeIcone.arrastar, cor: c.roxoTexto, tamanho: corpo * 1.1))),
        ]),
      );
    }

    final de = _de;
    final t = Curves.easeOut.transform(_anim.value);
    // Quanto cada linha escorrega para abrir espaço (a pega sai do lugar e vai para _alvo).
    double desloca(int p) {
      if (de == null) return 0;
      final h = _alturas[de];
      if (p > de && p <= _alvo) return -h;
      if (p < de && p >= _alvo) return h;
      return 0;
    }

    // O número de cada linha acompanha o lugar que ela vai ocupar.
    int numeroDe(int p) {
      if (de == null) return p + 1;
      if (p > de && p <= _alvo) return p;
      if (p < de && p >= _alvo) return p + 2;
      return p + 1;
    }

    final dyDaPega = _soltando ? _dyDoEspaco + (_dyAoSoltar - _dyDoEspaco) * t : _dy;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Arraste cada linha para pôr em ordem. As setas também movem.', style: TextStyle(fontSize: corpo * .8, color: c.suave)),
      const SizedBox(height: 8),
      Stack(
        key: _pilha,
        clipBehavior: Clip.none,
        fit: StackFit.passthrough,
        children: [
          if (de != null)
            Positioned(
              left: 0,
              right: 0,
              top: _topoDoEspaco(de, _alvo),
              height: _alturas[de] - 8,
              child: Moldura(
                fundo: c.roxo.withValues(alpha: .06),
                borda: c.roxo.withValues(alpha: .55),
                estilo: EstiloBorda.tracejada,
                larguraBorda: 2,
                raio: 14,
                semente: widget.d.semente + 77,
                child: const SizedBox.expand(),
              ),
            ),
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            for (var pos = 0; pos < _ordem.length; pos++)
              KeyedSubtree(
                key: _chaves[_ordem[pos]],
                child: AnimatedContainer(
                  duration: de == null ? Duration.zero : const Duration(milliseconds: 190),
                  curve: Curves.easeOutCubic,
                  transform: Matrix4.translationValues(0, desloca(pos), 0),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    dragStartBehavior: DragStartBehavior.down,
                    onVerticalDragStart: widget.c.travado ? null : (d) => _pega(pos, d),
                    onVerticalDragUpdate: widget.c.travado ? null : _arrasta,
                    onVerticalDragEnd: widget.c.travado ? null : (_) => _solta(),
                    onVerticalDragCancel: widget.c.travado ? null : _solta,
                    child: Opacity(
                      opacity: de == pos ? 0 : 1,
                      child: Padding(padding: const EdgeInsets.only(bottom: 8), child: cartao(pos, numero: numeroDe(pos))),
                    ),
                  ),
                ),
              ),
          ]),
          if (de != null)
            Positioned(
              left: 0,
              right: 0,
              top: _topos[de] + dyDaPega,
              child: IgnorePointer(
                child: ExcludeSemantics(
                  child: Transform.rotate(
                    angle: -.035 * t,
                    child: Transform.scale(
                      scale: 1 + .03 * t,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: Color.fromRGBO(0, 0, 0, .26 * t), blurRadius: 16 * t, offset: Offset(0, 8 * t))],
                        ),
                        child: cartao(de, comSetas: false, numero: _alvo + 1),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    ]);
  }
}

// ------------------------------------------------------------------- ligar

class ModoLigar extends ModoDePergunta {
  const ModoLigar();
  @override
  String get modo => 'ligar';
  @override
  String get nome => 'Ligar colunas';
  @override
  String get descricao => 'Arraste de um item até o par dele (ou toque num e depois no outro): uma linha liga os dois.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('pares', TipoDeCampo.lista, obrigatorio: true, nota: '[esquerda, direita][]'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _Ligar(d: d, c: c);
}

class _Ligar extends StatefulWidget {
  const _Ligar({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_Ligar> createState() => _LigarState();
}

class _LigarState extends State<_Ligar> {
  late final List<List<String>> _pares = [
    for (final p in lerLista(widget.d['pares'])) [for (final x in lerLista(p)) lerTexto(x) ?? ''],
  ];
  late final List<int> _direita = embaralhar([for (var i = 0; i < _pares.length; i++) i], widget.d.semente + 5);
  final Map<int, int> _liga = {}; // esquerda -> direita (índice do par)
  int? _atual;
  Map<int, bool>? _res;
  late final _esq = [for (var i = 0; i < _pares.length; i++) GlobalKey()];
  late final _dir = [for (var i = 0; i < _pares.length; i++) GlobalKey()];
  final _caixa = GlobalKey();
  List<(Offset, Offset, int)> _linhas = [];
  (Offset, Offset)? _elastico; // linha esticada enquanto o dedo arrasta
  Offset? _origem; // onde ela começa (medido antes de o item sair do lugar)

  @override
  void initState() {
    super.initState();
    final salvo = lerMapa(widget.c.salvo?['estado']);
    for (final e in salvo.entries) {
      final k = int.tryParse(e.key), v = lerInteiro(e.value);
      if (k != null && v != null) _liga[k] = v;
    }
    widget.c.verificar = _verificar;
    widget.c.revelar = () => setState(() {
          for (var i = 0; i < _pares.length; i++) {
            _liga[i] = i;
          }
          _depois();
        });
    widget.c.addListener(_recarrega);
    _depois();
  }

  void _recarrega() => setState(() {});

  @override
  void dispose() {
    widget.c.removeListener(_recarrega);
    super.dispose();
  }

  /// Mede as caixas depois do layout para desenhar as linhas.
  void _depois() => WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final base = _caixa.currentContext?.findRenderObject() as RenderBox?;
        if (base == null || !base.attached) return;
        final novas = <(Offset, Offset, int)>[];
        for (final e in _liga.entries) {
          final a = _esq[e.key].currentContext?.findRenderObject() as RenderBox?;
          final b = _dir[e.value].currentContext?.findRenderObject() as RenderBox?;
          if (a == null || b == null) continue;
          final pa = base.globalToLocal(a.localToGlobal(Offset(a.size.width, a.size.height / 2)));
          final pb = base.globalToLocal(b.localToGlobal(Offset(0, b.size.height / 2)));
          novas.add((pa, pb, e.key));
        }
        if (novas.length != _linhas.length || [for (var i = 0; i < novas.length; i++) novas[i] != _linhas[i]].contains(true)) setState(() => _linhas = novas);
      });

  void _tocarEsq(int i) {
    if (widget.c.travado) return;
    AmbienteDaLicao.tocar(context, Efeito.pegar);
    setState(() {
      _atual = _atual == i ? null : i;
      if (_atual != null) _liga.remove(i);
      _res = null;
    });
    _depois();
  }

  void _tocarDir(int j) {
    if (widget.c.travado || _atual == null) return;
    AmbienteDaLicao.tocar(context, Efeito.encaixar);
    setState(() {
      _liga.removeWhere((_, v) => v == j);
      _liga[_atual!] = j;
      _atual = null;
      _res = null;
    });
    _depois();
  }

  /// Soltar um item de um lado sobre um item do outro liga os dois.
  void _ligar(int esq, int dir) {
    if (widget.c.travado) return;
    AmbienteDaLicao.tocar(context, Efeito.encaixar);
    setState(() {
      _liga.removeWhere((k, v) => k == esq || v == dir);
      _liga[esq] = dir;
      _atual = null;
      _res = null;
      _elastico = null;
    });
    _depois();
  }

  void _comecaArrasto(bool esquerda, int i) {
    final base = _caixa.currentContext?.findRenderObject() as RenderBox?;
    final caixa = (esquerda ? _esq[i] : _dir[i]).currentContext?.findRenderObject() as RenderBox?;
    if (base != null && caixa != null && base.attached && caixa.attached) {
      _origem = base.globalToLocal(caixa.localToGlobal(Offset(esquerda ? caixa.size.width : 0, caixa.size.height / 2)));
    }
    setState(() {
      if (esquerda) {
        _liga.remove(i);
      } else {
        _liga.removeWhere((_, v) => v == i);
      }
      _atual = null;
      _res = null;
    });
    _depois();
  }

  void _moveArrasto(Offset global) {
    final base = _caixa.currentContext?.findRenderObject() as RenderBox?;
    final origem = _origem;
    if (base == null || origem == null || !base.attached) return;
    setState(() => _elastico = (origem, base.globalToLocal(global)));
  }

  ResultadoDaPergunta _verificar() {
    if (_liga.length < _pares.length) return const ResultadoDaPergunta.faltou('Ligue todos os pares.');
    final res = {for (final e in _liga.entries) e.key: e.key == e.value};
    final n = res.values.where((x) => x).length;
    setState(() => _res = res);
    return ResultadoDaPergunta(ok: n == _pares.length, msg: '$n de ${_pares.length} ligações certas.', valor: '$n de ${_pares.length}', estado: {for (final e in _liga.entries) '${e.key}': e.value});
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    Widget item(GlobalKey k, String t, {required bool ativo, bool? ok, bool ligado = false, int semente = 1}) => ConstrainedBox(
          key: k,
          constraints: const BoxConstraints(minHeight: 48),
          child: Moldura(
            fundo: ok == null ? (ativo ? c.roxo.withValues(alpha: .14) : c.cartao) : (ok ? c.ok : c.ruim),
            borda: ok == null ? (ativo || ligado ? c.roxo : c.linha) : _borda(c, ok, c.linha),
            larguraBorda: ativo ? 2.4 : 1.8,
            raio: 12,
            semente: semente,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Center(child: TextoRico(t, alinhar: TextAlign.center)),
          ),
        );
    // Cada item é origem (arrasta na hora) e destino (recebe o item do outro lado).
    Widget lado(bool esquerda, int i, {required bool ativo, bool? ok, required bool ligado, required VoidCallback aoTocar, required int semente}) {
      final k = esquerda ? _esq[i] : _dir[i];
      final texto = _pares[i][esquerda ? 0 : 1];
      return DragTarget<(bool, int)>(
        onWillAcceptWithDetails: (d) => !widget.c.travado && d.data.$1 != esquerda,
        onAcceptWithDetails: (d) => esquerda ? _ligar(i, d.data.$2) : _ligar(d.data.$2, i),
        builder: (context, candidatos, _) => Draggable<(bool, int)>(
          data: (esquerda, i),
          maxSimultaneousDrags: widget.c.travado ? 0 : 1,
          dragAnchorStrategy: (_, _, _) => const Offset(12, 12),
          onDragStarted: () => _comecaArrasto(esquerda, i),
          onDragUpdate: (d) => _moveArrasto(d.globalPosition),
          onDragEnd: (_) {
            _origem = null;
            setState(() => _elastico = null);
            _depois();
          },
          feedback: Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(shape: BoxShape.circle, color: c.roxo, boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 3))]),
          ),
          childWhenDragging: Opacity(opacity: .55, child: item(GlobalKey(), texto, ativo: true, semente: semente)),
          child: GestureDetector(
            key: ValueKey('ligar-${esquerda ? 'e' : 'd'}$i'),
            behavior: HitTestBehavior.opaque,
            onTap: aoTocar,
            child: item(k, texto, ativo: ativo || candidatos.isNotEmpty, ok: ok, ligado: ligado, semente: semente),
          ),
        ),
      );
    }

    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    return Stack(key: _caixa, children: [
      Positioned.fill(child: IgnorePointer(child: CustomPaint(painter: _PintorDeLigacoes(_linhas, c, _res, _elastico)))),
      Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text('Arraste de um item até o par dele, ou toque num e depois no outro.', style: TextStyle(fontSize: corpo * .8, color: c.suave)),
        ),
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(
            child: Column(children: [
              for (var i = 0; i < _pares.length; i++)
                Padding(padding: const EdgeInsets.only(bottom: 10), child: lado(true, i, ativo: _atual == i, ok: _res?[i], ligado: _liga.containsKey(i), aoTocar: () => _tocarEsq(i), semente: widget.d.semente + i)),
            ]),
          ),
          const SizedBox(width: 56),
          Expanded(
            child: Column(children: [
              for (final j in _direita)
                Padding(padding: const EdgeInsets.only(bottom: 10), child: lado(false, j, ativo: false, ligado: _liga.containsValue(j), aoTocar: () => _tocarDir(j), semente: widget.d.semente + 20 + j)),
            ]),
          ),
        ]),
      ]),
    ]);
  }
}

class _PintorDeLigacoes extends CustomPainter {
  _PintorDeLigacoes(this.linhas, this.c, this.res, [this.elastico]);
  final List<(Offset, Offset, int)> linhas;
  final CoresBlocos c;
  final Map<int, bool>? res;
  final (Offset, Offset)? elastico;

  @override
  void paint(Canvas canvas, Size size) {
    for (final (a, b, i) in linhas) {
      final ok = res?[i];
      final p = Paint()
        ..color = ok == null ? c.roxo : (ok ? c.okBorda : c.vermelho)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      final meio = (a.dx + b.dx) / 2;
      canvas.drawPath(Path()..moveTo(a.dx, a.dy)..cubicTo(meio, a.dy, meio, b.dy, b.dx, b.dy), p);
      canvas.drawCircle(a, 4, Paint()..color = p.color);
      canvas.drawCircle(b, 4, Paint()..color = p.color);
    }
    final e = elastico;
    if (e != null) {
      final (a, b) = e;
      final p = Paint()
        ..color = c.roxo.withValues(alpha: .75)
        ..strokeWidth = 3.2
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;
      canvas.drawPath(tracejar(Path()..moveTo(a.dx, a.dy)..lineTo(b.dx, b.dy), traco: 7, vao: 5), p);
      canvas.drawCircle(a, 4, Paint()..color = c.roxo);
    }
  }

  @override
  bool shouldRepaint(_PintorDeLigacoes o) => o.linhas != linhas || o.res != res || o.c != c || o.elastico != elastico;
}

// -------------------------------------------------------------- classificar

class ModoClassificar extends ModoDePergunta {
  const ModoClassificar();
  @override
  String get modo => 'classificar';
  @override
  String get nome => 'Classificar em grupos';
  @override
  String get descricao => 'Arraste (ou toque) cada item para a caixa do grupo. O que já foi colocado também se arrasta, de um grupo para outro ou de volta ao banco.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('grupos', TipoDeCampo.lista, obrigatorio: true, nota: 'texto[]'),
        ParametroDeBloco('itens', TipoDeCampo.lista, obrigatorio: true, nota: '{t, g}[]; g = índice do grupo'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _Classificar(d: d, c: c);
}

class _Classificar extends StatefulWidget {
  const _Classificar({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_Classificar> createState() => _ClassificarState();
}

class _ClassificarState extends State<_Classificar> {
  late final List<String> _grupos = [for (final g in lerLista(widget.d['grupos'])) lerTexto(g) ?? ''];
  late final List<Map<String, Object?>> _itens = [for (final i in lerLista(widget.d['itens'])) lerMapa(i)];
  late final List<int> _ordem = embaralhar([for (var i = 0; i < _itens.length; i++) i], widget.d.semente + 11);
  final Map<int, int> _onde = {}; // item -> grupo
  int? _sel;
  Map<int, bool>? _res;

  @override
  void initState() {
    super.initState();
    final salvo = lerMapa(widget.c.salvo?['estado']);
    for (final e in salvo.entries) {
      final k = int.tryParse(e.key), v = lerInteiro(e.value);
      if (k != null && v != null) _onde[k] = v;
    }
    widget.c.verificar = _verificar;
    widget.c.revelar = () => setState(() {
          for (var i = 0; i < _itens.length; i++) {
            _onde[i] = lerInteiro(_itens[i]['g']) ?? 0;
          }
        });
    widget.c.addListener(_recarrega);
  }

  void _recarrega() => setState(() {});

  @override
  void dispose() {
    widget.c.removeListener(_recarrega);
    super.dispose();
  }

  void _por(int item, int grupo) {
    if (widget.c.travado) return;
    AmbienteDaLicao.tocar(context, Efeito.encaixar);
    setState(() {
      _onde[item] = grupo;
      _sel = null;
      _res = null;
    });
  }

  ResultadoDaPergunta _verificar() {
    if (_onde.length < _itens.length) return const ResultadoDaPergunta.faltou('Classifique todos os itens.');
    final res = {for (final e in _onde.entries) e.key: lerInteiro(_itens[e.key]['g']) == e.value};
    final n = res.values.where((x) => x).length;
    setState(() => _res = res);
    return ResultadoDaPergunta(ok: n == _itens.length, msg: '$n de ${_itens.length} no grupo certo.', valor: '$n de ${_itens.length}', estado: {for (final e in _onde.entries) '${e.key}': e.value});
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    Widget ficha(int i, {bool selecionada = false, bool? ok}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: ok == null ? c.cartao : (ok ? c.ok : c.ruim),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: ok == null ? c.roxo : _borda(c, ok, c.linha), width: selecionada ? 2.6 : 1.6),
          ),
          child: Text('${_itens[i]['t'] ?? ''}', style: FonteBloco.titulo.estilo(tamanho: corpo * .9, cor: c.tinta, peso: FontWeight.w700)),
        );
    final solta = [for (final i in _ordem) if (!_onde.containsKey(i)) i];
    Widget arrastavel(int i, {bool? ok, bool pegavel = true}) {
      Widget voa() => DefaultTextStyle(
            style: DefaultTextStyle.of(context).style,
            child: DecoratedBox(
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 10, offset: Offset(0, 4))]),
              child: ficha(i, selecionada: true),
            ),
          );
      return Draggable<int>(
        data: i,
        maxSimultaneousDrags: widget.c.travado ? 0 : 1,
        feedback: voa(),
        childWhenDragging: Opacity(opacity: .3, child: ficha(i, ok: ok)),
        child: GestureDetector(
          onTap: widget.c.travado
              ? null
              : () {
                  AmbienteDaLicao.tocar(context, Efeito.pegar);
                  setState(() {
                    if (_onde.containsKey(i)) {
                      _onde.remove(i);
                      _res = null;
                    } else {
                      _sel = _sel == i ? null : i;
                    }
                  });
                },
          child: ficha(i, selecionada: _sel == i, ok: ok),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // O banco também recebe: soltar um item aqui o tira do grupo.
      DragTarget<int>(
        onAcceptWithDetails: (d) {
          if (widget.c.travado) return;
          setState(() {
            _onde.remove(d.data);
            _res = null;
          });
        },
        builder: (context, candidatos, _) => AnimatedContainer(
          duration: const Duration(milliseconds: 120),
          constraints: const BoxConstraints(minHeight: 46),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(color: candidatos.isNotEmpty ? c.roxo.withValues(alpha: .08) : null, borderRadius: BorderRadius.circular(14)),
          child: solta.isEmpty
              ? Center(child: Text('Todos os itens estão nos grupos.', style: TextStyle(fontSize: corpo * .85, color: c.suave)))
              : Wrap(spacing: 8, runSpacing: 8, children: [for (final i in solta) arrastavel(i)]),
        ),
      ),
      const SizedBox(height: 12),
      LayoutBuilder(builder: (context, k) {
        final colunas = _grupos.length > 2 && k.maxWidth >= 360 ? 2 : 1;
        final w = (k.maxWidth - 10 * (colunas - 1)) / colunas;
        return Wrap(spacing: 10, runSpacing: 10, children: [
          for (var g = 0; g < _grupos.length; g++)
            SizedBox(
              width: w,
              child: DragTarget<int>(
                onAcceptWithDetails: (d) => _por(d.data, g),
                builder: (context, candidatos, _) => GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _sel == null ? null : () => _por(_sel!, g),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 84),
                    child: Moldura(
                      fundo: candidatos.isNotEmpty || (_sel != null) ? c.roxo.withValues(alpha: .08) : c.cartao,
                      borda: candidatos.isNotEmpty ? c.roxo : c.linha,
                      estilo: EstiloBorda.tracejada,
                      larguraBorda: 2,
                      raio: 14,
                      semente: widget.d.semente + g,
                      padding: const EdgeInsets.all(10),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        Text(_grupos[g], style: FonteBloco.titulo.estilo(tamanho: corpo * .95, cor: c.tinta, peso: FontWeight.w700)),
                        const SizedBox(height: 6),
                        Wrap(spacing: 6, runSpacing: 6, children: [
                          for (final e in _onde.entries)
                            if (e.value == g) arrastavel(e.key, ok: _res?[e.key]),
                        ]),
                      ]),
                    ),
                  ),
                ),
              ),
            ),
        ]);
      }),
      const SizedBox(height: 6),
      Text('Arraste cada item até o grupo (ou toque no item e depois no grupo). Arraste de volta ou toque num item colocado para tirar.', style: TextStyle(fontSize: corpo * .8, color: c.suave)),
    ]);
  }
}

// ------------------------------------------------------------ clicarImagem

class ModoClicarImagem extends ModoDePergunta {
  const ModoClicarImagem();
  @override
  String get modo => 'clicarImagem';
  @override
  String get nome => 'Tocar na imagem';
  @override
  String get descricao => 'O aluno marca um lugar; certo se cair dentro do alvo.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('svg', TipoDeCampo.qualquer, nota: 'ilustração do catálogo (ou use `imagem`)'),
        ParametroDeBloco('imagem', TipoDeCampo.asset),
        ParametroDeBloco('alvo', TipoDeCampo.objeto, obrigatorio: true, nota: '{x, y, r} em % da imagem'),
        ParametroDeBloco('proporcao', TipoDeCampo.numero, padrao: 1.33, nota: 'largura ÷ altura'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _ClicarImagem(d: d, c: c);
}

class _ClicarImagem extends StatefulWidget {
  const _ClicarImagem({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_ClicarImagem> createState() => _ClicarImagemState();
}

class _ClicarImagemState extends State<_ClicarImagem> {
  Offset? _p; // em %
  bool? _ok;
  bool _mostraAlvo = false;

  Map<String, Object?> get _alvo => lerMapa(widget.d['alvo']);

  @override
  void initState() {
    super.initState();
    final s = lerLista(widget.c.salvo?['estado']);
    if (s.length == 2) _p = Offset(lerNumero(s[0]) ?? 0, lerNumero(s[1]) ?? 0);
    widget.c.verificar = _verificar;
    widget.c.revelar = () => setState(() => _mostraAlvo = true);
    widget.c.addListener(_recarrega);
    if (widget.c.salvo?['feito'] == true) {
      _ok = widget.c.salvo?['ok'] as bool?;
      _mostraAlvo = _ok == false;
    }
  }

  void _recarrega() => setState(() {});

  @override
  void dispose() {
    widget.c.removeListener(_recarrega);
    super.dispose();
  }

  ResultadoDaPergunta _verificar() {
    if (_p == null) return const ResultadoDaPergunta.faltou('Toque na imagem.');
    final a = _alvo;
    final d = (Offset(lerNumero(a['x']) ?? 0, lerNumero(a['y']) ?? 0) - _p!).distance;
    final ok = d <= (lerNumero(a['r']) ?? 8);
    setState(() => _ok = ok);
    return ResultadoDaPergunta(ok: ok, msg: ok ? '' : 'Não foi aí.', valor: '${_p!.dx.round()}, ${_p!.dy.round()}', estado: [_p!.dx, _p!.dy]);
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final svg = widget.d['svg'];
    final id = lerTexto(widget.d['imagem']) ?? (svg is List && svg.isNotEmpty ? 'svg:${svg.first}' : (svg != null ? 'svg:$svg' : null));
    final img = imagemDe(context, id);
    final prop = lerNumero(widget.d['proporcao']) ?? 4 / 3;
    final a = _alvo;
    Widget marca(Offset p, Color cor, double raioPct, {bool vazado = false}) => Positioned.fill(
          child: LayoutBuilder(builder: (context, k) {
            final r = raioPct / 100 * k.maxWidth;
            return Stack(children: [
              Positioned(
                left: p.dx / 100 * k.maxWidth - r,
                top: p.dy / 100 * k.maxHeight - r,
                child: Container(width: r * 2, height: r * 2, decoration: BoxDecoration(shape: BoxShape.circle, color: vazado ? null : cor.withValues(alpha: .25), border: Border.all(color: cor, width: 3))),
              ),
            ]);
          }),
        );
    return LayoutBuilder(builder: (context, k) {
      return GestureDetector(
        onTapDown: widget.c.travado
            ? null
            : (d) {
                final box = d.localPosition;
                AmbienteDaLicao.tocar(context, Efeito.pegar);
                setState(() {
                  _p = Offset((box.dx / k.maxWidth * 100).clamp(0, 100), (box.dy / (k.maxWidth / prop) * 100).clamp(0, 100));
                  _ok = null;
                });
              },
        child: AspectRatio(
          aspectRatio: prop,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(fit: StackFit.expand, children: [
              if (img == null) ImagemReservada(nome: id?.replaceFirst('svg:', '') ?? 'imagem', proporcao: prop) else Image(image: img, fit: BoxFit.cover),
              if (_p != null) marca(_p!, _ok == null ? c.roxo : (_ok! ? c.okBorda : c.vermelho), 4.5, vazado: true),
              if (_mostraAlvo) marca(Offset(lerNumero(a['x']) ?? 0, lerNumero(a['y']) ?? 0), c.okBorda, lerNumero(a['r']) ?? 8),
            ]),
          ),
        ),
      );
    });
  }
}

// ------------------------------------------------------------- pontoGrafico

class ModoPontoGrafico extends ModoDePergunta {
  const ModoPontoGrafico();
  @override
  String get modo => 'pontoGrafico';
  @override
  String get nome => 'Marcar ponto no plano';
  @override
  String get descricao => 'O aluno toca no plano cartesiano. Reconhece o erro de trocar x com y.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('alvo', TipoDeCampo.objeto, obrigatorio: true, nota: '{x, y}'),
        ParametroDeBloco('grade', TipoDeCampo.objeto, nota: '{min, max}; padrão -5 a 5'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _PontoGrafico(d: d, c: c);
}

class _PontoGrafico extends StatefulWidget {
  const _PontoGrafico({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_PontoGrafico> createState() => _PontoGraficoState();
}

class _PontoGraficoState extends State<_PontoGrafico> {
  Offset? _p; // coordenadas do plano, inteiras
  bool? _ok;
  bool _mostraAlvo = false;

  int get _min => lerInteiro(lerMapa(widget.d['grade'])['min']) ?? -5;
  int get _max => lerInteiro(lerMapa(widget.d['grade'])['max']) ?? 5;
  Offset get _alvo => Offset(lerNumero(lerMapa(widget.d['alvo'])['x']) ?? 0, lerNumero(lerMapa(widget.d['alvo'])['y']) ?? 0);

  @override
  void initState() {
    super.initState();
    final s = lerLista(widget.c.salvo?['estado']);
    if (s.length == 2) _p = Offset(lerNumero(s[0]) ?? 0, lerNumero(s[1]) ?? 0);
    widget.c.verificar = _verificar;
    widget.c.revelar = () => setState(() => _mostraAlvo = true);
    widget.c.addListener(_recarrega);
    if (widget.c.salvo?['feito'] == true) {
      _ok = widget.c.salvo?['ok'] as bool?;
      _mostraAlvo = _ok == false;
    }
  }

  void _recarrega() => setState(() {});

  @override
  void dispose() {
    widget.c.removeListener(_recarrega);
    super.dispose();
  }

  ResultadoDaPergunta _verificar() {
    if (_p == null) return const ResultadoDaPergunta.faltou('Toque no plano para marcar o ponto.');
    final ok = _p == _alvo;
    final trocou = _p!.dx == _alvo.dy && _p!.dy == _alvo.dx;
    setState(() => _ok = ok);
    return ResultadoDaPergunta(
      ok: ok,
      msg: ok ? '' : (trocou ? 'Você trocou x com y: primeiro anda na horizontal.' : 'Não é esse ponto.'),
      valor: '(${_p!.dx.round()}, ${_p!.dy.round()})',
      estado: [_p!.dx, _p!.dy],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: AspectRatio(
          aspectRatio: 1,
          child: LayoutBuilder(builder: (context, k) {
            final lado = k.maxWidth;
            final n = _max - _min;
            final margem = lado * .06;
            final passo = (lado - 2 * margem) / n;
            return GestureDetector(
              onTapDown: widget.c.travado
                  ? null
                  : (d) {
                      final x = ((d.localPosition.dx - margem) / passo).round() + _min;
                      final y = _max - ((d.localPosition.dy - margem) / passo).round();
                      AmbienteDaLicao.tocar(context, Efeito.pegar);
                      setState(() {
                        _p = Offset(x.clamp(_min, _max).toDouble(), y.clamp(_min, _max).toDouble());
                        _ok = null;
                      });
                    },
              child: CustomPaint(
                painter: _PintorDoPlano(c, _min, _max, _p, _ok, _mostraAlvo ? _alvo : null, DefaultTextStyle.of(context).style),
                size: Size.square(lado),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _PintorDoPlano extends CustomPainter {
  _PintorDoPlano(this.c, this.min, this.max, this.p, this.ok, this.alvo, this.estilo);
  final CoresBlocos c;
  final int min, max;
  final Offset? p, alvo;
  final bool? ok;
  final TextStyle estilo;

  @override
  void paint(Canvas canvas, Size size) {
    final lado = size.width, margem = lado * .06;
    final n = max - min;
    final passo = (lado - 2 * margem) / n;
    double px(num x) => margem + (x - min) * passo;
    double py(num y) => margem + (max - y) * passo;
    final grade = Paint()
      ..color = c.linha
      ..strokeWidth = 1;
    for (var i = min; i <= max; i++) {
      canvas.drawLine(Offset(px(i), margem), Offset(px(i), lado - margem), grade);
      canvas.drawLine(Offset(margem, py(i)), Offset(lado - margem, py(i)), grade);
    }
    final eixo = Paint()
      ..color = c.tinta
      ..strokeWidth = 2;
    if (min <= 0 && max >= 0) {
      canvas.drawLine(Offset(margem, py(0)), Offset(lado - margem, py(0)), eixo);
      canvas.drawLine(Offset(px(0), margem), Offset(px(0), lado - margem), eixo);
    }
    void texto(String t, Offset o, {TextAlign a = TextAlign.center}) {
      final tp = TextPainter(text: TextSpan(text: t, style: estilo.copyWith(fontSize: 11, color: c.suave)), textDirection: TextDirection.ltr)..layout();
      canvas.save();
      canvas.translate(o.dx - (a == TextAlign.center ? tp.width / 2 : tp.width), o.dy - tp.height / 2);
      tp.paint(canvas, Offset.zero);
      canvas.restore();
    }

    final passoRotulo = n > 12 ? 2 : 1;
    for (var i = min; i <= max; i += passoRotulo) {
      if (i == 0) continue;
      texto('$i', Offset(px(i), py(0).clamp(margem, lado - margem - 8) + 10));
      texto('$i', Offset(px(0).clamp(margem + 14, lado) - 4, py(i)), a: TextAlign.right);
    }
    texto('x', Offset(lado - margem + 2, py(0) - 10));
    texto('y', Offset(px(0) + 10, margem - 2));
    void ponto(Offset q, Color cor, {bool aro = false}) {
      final o = Offset(px(q.dx), py(q.dy));
      canvas.drawCircle(o, aro ? 11 : 8, Paint()
        ..color = cor
        ..style = aro ? PaintingStyle.stroke : PaintingStyle.fill
        ..strokeWidth = 3);
      if (!aro) texto('(${q.dx.round()}, ${q.dy.round()})', o + Offset(math.min(28, lado - o.dx - 20) * 1.0, -14));
    }

    if (alvo != null) ponto(alvo!, c.okBorda, aro: true);
    if (p != null) ponto(p!, ok == null ? c.roxo : (ok! ? c.okBorda : c.vermelho));
  }

  @override
  bool shouldRepaint(_PintorDoPlano o) => o.p != p || o.ok != ok || o.alvo != alvo || o.c != c || o.min != min || o.max != max;
}
