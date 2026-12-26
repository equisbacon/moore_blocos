import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../comum/botao.dart';
import '../comum/moldura.dart';
import '../comum/rascunho.dart';
import '../licao/ambiente.dart';
import '../licao/estado.dart';
import '../modelo/licao.dart';
import '../modelo/valores.dart';
import '../registro/definicao.dart';
import '../tema/cores_blocos.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';
import '../texto/texto_rico.dart';
import 'comum.dart';
import 'definicao.dart';

// ------------------------------------------------------------------ mapa

const _madeira = Color(0xFF7A5A32);
const _pergaminho = Color(0xFFF6EAC9);
const _tintaDoMapa = Color(0xFF8C6A35);
const _tomate = Color(0xFFC0392B);
const _acerto = Color(0xFF1FA463);

/// Mapa do tesouro: cada número abre uma pista que é uma pergunta.
class DefMapa extends DefinicaoDePagina {
  const DefMapa();

  @override
  String get tipo => 'mapa';
  @override
  String get nome => 'Mapa do tesouro';
  @override
  String get subtitulo => 'pistas que são perguntas';
  @override
  String get descricao => 'Mapa com números; cada número abre uma pista com pergunta. O último é o X.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('titulo', TipoDeCampo.textoRico),
        ParametroDeBloco('pistas', TipoDeCampo.lista, obrigatorio: true, nota: '{x %, y %, titulo?, pista, opcoes, correta, seAcertar, seErrar, tesouro?}[]'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => _Mapa(pagina: pagina, contexto: contexto);
}

class _Pista {
  _Pista(Map<String, Object?> d, this.indice)
      : x = (lerNumero(d['x']) ?? 50).toDouble().clamp(0, 100).toDouble(),
        y = (lerNumero(d['y']) ?? 50).toDouble().clamp(0, 100).toDouble(),
        titulo = lerTexto(d['titulo']) ?? 'Pista ${indice + 1}',
        pista = lerTexto(d['pista']) ?? '',
        opcoes = [for (final o in lerLista(d['opcoes'])) lerTexto(o) ?? ''],
        correta = lerInteiro(d['correta']) ?? 0,
        seAcertar = lerTexto(d['seAcertar']) ?? '',
        seErrar = lerTexto(d['seErrar']) ?? '',
        tesouro = lerBool(d['tesouro']);
  final int indice;
  final double x, y;
  final String titulo, pista, seAcertar, seErrar;
  final List<String> opcoes;
  final int correta;
  final bool tesouro;
}

class _Mapa extends StatefulWidget {
  const _Mapa({required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  State<_Mapa> createState() => _MapaState();
}

class _MapaState extends State<_Mapa> {
  late final List<_Pista> _pistas = [for (var i = 0; i < lerLista(widget.pagina.dados['pistas']).length; i++) _Pista(lerMapa(lerLista(widget.pagina.dados['pistas'])[i]), i)];
  final _resolvidas = <int>{};

  /// Opções já tocadas por pista (true = certa).
  final _tentativas = <int, Map<int, bool>>{};
  int? _aberta;

  void _abrir(int i) {
    setState(() {
      _aberta = i;
      if (_pistas[i].opcoes.isEmpty) _resolvidas.add(i);
    });
    AmbienteDaLicao.maybeDe(context)?.sons?.tocar(Efeito.pegar);
  }

  void _escolher(int j) {
    final i = _aberta!;
    final p = _pistas[i];
    final ok = j == p.correta;
    setState(() {
      (_tentativas[i] ??= {})[j] = ok;
      if (ok) _resolvidas.add(i);
    });
    final a = AmbienteDaLicao.maybeDe(context);
    a?.sons?.tocar(ok ? Efeito.acerto : Efeito.erro);
    a?.estado.emitir(EventoDaLicao(widget.pagina.id, 'respondeu', correto: ok, valores: {'pista': i, 'indice': j}));
    if (ok && _resolvidas.length == _pistas.length) a?.sons?.tocar(Efeito.concluir);
  }

  @override
  Widget build(BuildContext context) {
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final completo = _pistas.isNotEmpty && _resolvidas.length == _pistas.length;
    final semente = sementeDe(widget.pagina.id);
    final aberta = _aberta == null ? null : _pistas[_aberta!];

    return TemaBlocos.trocar(
      context,
      cores: CoresBlocos.claro,
      child: PaginaSimples(
        contexto: widget.contexto,
        fundo: (f) => ColoredBox(color: _madeira, child: f),
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 60),
        child: DefaultTextStyle(
          style: FonteBloco.titulo.estilo(tamanho: 16 * k, cor: _pergaminho),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: DefaultTextStyle.merge(
                style: FonteBloco.livroTitulo.estilo(tamanho: 26 * k, cor: _pergaminho, altura: 1.15),
                child: TextoRico(lerTexto(widget.pagina.dados['titulo']) ?? '', alinhar: TextAlign.center),
              ),
            ),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: AspectRatio(
                  aspectRatio: 300 / 320,
                  child: LayoutBuilder(
                    builder: (context, c) => Stack(clipBehavior: Clip.none, children: [
                      Positioned.fill(
                        child: CustomPaint(painter: _PintorDoMapa(_pistas, _resolvidas, semente)),
                      ),
                      for (final p in _pistas)
                        Positioned(
                          left: c.maxWidth * p.x / 100 - 22,
                          top: c.maxHeight * p.y / 100 - 22,
                          width: 44,
                          height: 44,
                          child: _Alfinete(p, resolvida: _resolvidas.contains(p.indice), aberta: _aberta == p.indice, aoTocar: () => _abrir(p.indice)),
                        ),
                    ]),
                  ),
                ),
              ),
            ),
            if (aberta != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: _PainelDaPista(key: ValueKey(aberta.indice), pista: aberta, tentativas: _tentativas[aberta.indice] ?? const {}, aoEscolher: _escolher, k: k),
              ),
            Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Text(
                completo ? 'Mapa completo!' : 'Toque nos números em ordem.',
                textAlign: TextAlign.center,
                style: FonteBloco.titulo.estilo(tamanho: 14 * k, cor: _pergaminho, peso: completo ? FontWeight.w700 : null),
              ),
            ),
          ]),
        ),
      ),
    );
  }
}

class _Alfinete extends StatelessWidget {
  const _Alfinete(this.pista, {required this.resolvida, required this.aberta, required this.aoTocar});
  final _Pista pista;
  final bool resolvida, aberta;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: 'Pista ${pista.indice + 1}',
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: aoTocar,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: aberta ? 40 : 36,
              height: aberta ? 40 : 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: resolvida ? _acerto : _tomate,
                border: Border.all(color: _pergaminho, width: 3),
                boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 5, offset: Offset(0, 2))],
              ),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(pista.tesouro ? 'X' : '${pista.indice + 1}', style: FonteBloco.titulo.estilo(tamanho: 16, cor: const Color(0xFFFFFFFF), peso: FontWeight.w700)),
              ),
            ),
          ),
        ),
      );
}

class _PainelDaPista extends StatelessWidget {
  const _PainelDaPista({super.key, required this.pista, required this.tentativas, required this.aoEscolher, required this.k});
  final _Pista pista;
  final Map<int, bool> tentativas;
  final void Function(int j) aoEscolher;
  final double k;

  @override
  Widget build(BuildContext context) {
    final texto = FonteBloco.titulo.estilo(tamanho: 16 * k, cor: const Color(0xFF2E2110), altura: 1.4);
    final acertou = tentativas.containsValue(true);
    final erro = tentativas.isNotEmpty && !acertou;
    final resposta = acertou ? pista.seAcertar : (erro ? pista.seErrar : '');
    return DecoratedBox(
      decoration: BoxDecoration(color: _pergaminho, borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: DefaultTextStyle(
          style: texto,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Text(pista.titulo, style: texto.copyWith(fontWeight: FontWeight.w700)),
            Padding(padding: const EdgeInsets.symmetric(vertical: 4), child: TextoRico(pista.pista)),
            if (pista.opcoes.isNotEmpty)
              Wrap(spacing: 6, runSpacing: 6, children: [
                for (var j = 0; j < pista.opcoes.length; j++)
                  Semantics(
                    button: true,
                    label: pista.opcoes[j],
                    excludeSemantics: true,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: acertou ? null : () => aoEscolher(j),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 40),
                        child: Moldura(
                          fundo: tentativas[j] == null ? const Color(0xFFFFFFFF) : (tentativas[j]! ? const Color(0xFFC6F6D5) : const Color(0xFFFFD0CB)),
                          borda: _tintaDoMapa,
                          raio: 10,
                          semente: j + 2,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          child: Center(widthFactor: 1, child: TextoRico(pista.opcoes[j], estilo: texto.copyWith(color: const Color(0xFF222222)))),
                        ),
                      ),
                    ),
                  ),
              ]),
            if (resposta.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: TextoRico(resposta)),
          ]),
        ),
      ),
    );
  }
}

/// O pergaminho em traço de mão, rio, montanhas e o caminho já percorrido.
class _PintorDoMapa extends CustomPainter {
  _PintorDoMapa(this.pistas, this.resolvidas, this.semente) : _resolvidasCopia = {...resolvidas};
  final List<_Pista> pistas;
  final Set<int> resolvidas;
  final Set<int> _resolvidasCopia;
  final int semente;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 300, size.height / 320);
    final papel = Path()
      ..moveTo(20, 40)
      ..quadraticBezierTo(80, 10, 150, 30)
      ..quadraticBezierTo(220, 50, 280, 40)
      ..lineTo(280, 290)
      ..quadraticBezierTo(200, 315, 140, 295)
      ..quadraticBezierTo(80, 275, 20, 300)
      ..close();
    canvas.drawShadow(papel, const Color(0xFF000000), 6, true);
    desenharRascunho(canvas, papel, preencher: const Color(0xFFE9D6A6), tinta: _tintaDoMapa, largura: 3, semente: semente, amp: 1.2);

    // Manchas do papel envelhecido.
    final mancha = Paint()..color = const Color(0x1A8C6A35);
    canvas.drawCircle(const Offset(240, 70), 26, mancha);
    canvas.drawCircle(const Offset(60, 260), 32, mancha);
    canvas.drawCircle(const Offset(190, 250), 18, mancha);

    // Rio.
    final rio = Path()
      ..moveTo(40, 200)
      ..quadraticBezierTo(90, 150, 130, 190)
      ..quadraticBezierTo(170, 230, 250, 120);
    canvas.drawPath(tremer(rio, amp: 1, semente: semente + 2), Paint()..color = const Color(0xB37AA6D6)..style = PaintingStyle.stroke..strokeWidth = 10..strokeCap = StrokeCap.round);

    // Montanhas.
    final verde = Paint()..color = const Color(0xFF6B8F5A);
    canvas.drawPath(Path()..moveTo(40, 70)..relativeLineTo(14, -20)..relativeLineTo(14, 20)..close(), verde);
    canvas.drawPath(Path()..moveTo(60, 80)..relativeLineTo(12, -17)..relativeLineTo(12, 17)..close(), verde);
    final neve = Paint()..color = const Color(0xFFF6EAC9);
    canvas.drawPath(Path()..moveTo(54, 50)..relativeLineTo(-4.5, 6.5)..relativeLineTo(4.5, -2)..relativeLineTo(4.5, 2)..close(), neve);

    // Rosa dos ventos.
    final rosa = Paint()
      ..color = _tintaDoMapa
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    const c = Offset(252, 268);
    canvas.drawCircle(c, 13, rosa);
    canvas.drawLine(c.translate(0, -17), c.translate(0, 17), rosa);
    canvas.drawLine(c.translate(-17, 0), c.translate(17, 0), rosa);
    canvas.drawPath(Path()..moveTo(c.dx, c.dy - 17)..lineTo(c.dx - 4, c.dy - 8)..lineTo(c.dx + 4, c.dy - 8)..close(), Paint()..color = _tomate);
    _texto(canvas, 'N', c.translate(0, -27), 11, _tintaDoMapa, negrito: true);

    // Caminho já descoberto: tracejado entre pistas resolvidas e a próxima.
    final trilha = Paint()
      ..color = const Color(0xB38C6A35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i + 1 < pistas.length; i++) {
      if (!_resolvidasCopia.contains(i)) continue;
      final a = Offset(pistas[i].x * 3, pistas[i].y * 3.2);
      final b = Offset(pistas[i + 1].x * 3, pistas[i + 1].y * 3.2);
      final meio = Offset((a.dx + b.dx) / 2 + (b.dy - a.dy) * .12, (a.dy + b.dy) / 2 - (b.dx - a.dx) * .12);
      final caminho = Path()
        ..moveTo(a.dx, a.dy)
        ..quadraticBezierTo(meio.dx, meio.dy, b.dx, b.dy);
      canvas.drawPath(tracejar(caminho, traco: 5, vao: 5), trilha);
    }

    // Árvores e ondas para o mapa não ficar vazio.
    final tronco = Paint()..color = const Color(0xFF7A5A32)..style = PaintingStyle.stroke..strokeWidth = 2..strokeCap = StrokeCap.round;
    for (final a in const [Offset(96, 236), Offset(112, 246), Offset(84, 252), Offset(206, 222)]) {
      canvas.drawLine(a, a.translate(0, 9), tronco);
      canvas.drawCircle(a.translate(0, -3), 7, verde);
    }
    final onda = Paint()..color = const Color(0x807AA6D6)..style = PaintingStyle.stroke..strokeWidth = 1.6..strokeCap = StrokeCap.round;
    for (final a in const [Offset(46, 222), Offset(62, 232), Offset(200, 150), Offset(262, 138)]) {
      canvas.drawPath(Path()..moveTo(a.dx, a.dy)..quadraticBezierTo(a.dx + 4, a.dy - 4, a.dx + 8, a.dy)..quadraticBezierTo(a.dx + 12, a.dy + 4, a.dx + 16, a.dy), onda);
    }
    _texto(canvas, 'Cartografia: Moore, 1687', const Offset(140, 283), 12, _tintaDoMapa);
    canvas.restore();
  }

  void _texto(Canvas canvas, String t, Offset centro, double tamanho, Color cor, {bool negrito = false}) {
    final tp = TextPainter(
      text: TextSpan(text: t, style: FonteBloco.mao.estilo(tamanho: tamanho, cor: cor, peso: negrito ? FontWeight.w700 : null)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, centro - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(_PintorDoMapa old) => old.semente != semente || old._resolvidasCopia.length != _resolvidasCopia.length || !old._resolvidasCopia.containsAll(_resolvidasCopia);
}

// ---------------------------------------------------------------- dossiê

const _mesa = Color(0xFFC9A878);
const _fichaCapa = Color(0xFFE8D5A8);
const _fichaSuspeito = Color(0xFFF7EDD0);
const _carimbo = Color(0xFFB3261E);
const _tintaAzul = Color(0xFF1F3B8A);
const _tintaDossie = Color(0xFF2A2013);

/// Pasta de investigação: capa com carimbo e uma ficha por suspeito, que o
/// aluno descarta ou reabre.
class DefDossie extends DefinicaoDePagina {
  const DefDossie();

  @override
  String get tipo => 'dossie';
  @override
  String get nome => 'Dossiê';
  @override
  String get subtitulo => 'ficha de suspeitos';
  @override
  String get descricao => 'Pasta com carimbo, fotos presas por clipe e anotações. O aluno descarta suspeitos conforme a lógica.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('titulo', TipoDeCampo.textoRico),
        ParametroDeBloco('caso', TipoDeCampo.texto),
        ParametroDeBloco('carimbo', TipoDeCampo.texto, padrao: 'CONFIDENCIAL'),
        ParametroDeBloco('suspeitos', TipoDeCampo.lista, obrigatorio: true, nota: '{nome, pose, dados:[rótulo, valor][], nota}[]'),
        ParametroDeBloco('rodape', TipoDeCampo.textoRico),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => _Dossie(pagina: pagina, contexto: contexto);
}

class _Dossie extends StatefulWidget {
  const _Dossie({required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  State<_Dossie> createState() => _DossieState();
}

class _DossieState extends State<_Dossie> {
  final _fora = <int>{};

  void _alternar(int i, String nome) {
    setState(() => _fora.contains(i) ? _fora.remove(i) : _fora.add(i));
    final a = AmbienteDaLicao.maybeDe(context);
    a?.sons?.tocar(Efeito.pegar);
    a?.estado.emitir(EventoDaLicao(widget.pagina.id, _fora.contains(i) ? 'descartou' : 'reabriu', valores: {'indice': i, 'nome': nome}));
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final suspeitos = [for (final s in lerLista(d['suspeitos'])) lerMapa(s)];
    final carimbo = lerTexto(d['carimbo']) ?? 'CONFIDENCIAL';
    final rodape = lerTexto(d['rodape']) ?? '';
    const sombra = [BoxShadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 3))];

    final capa = DecoratedBox(
      decoration: BoxDecoration(color: _fichaCapa, borderRadius: BorderRadius.circular(6), boxShadow: sombra),
      child: Stack(clipBehavior: Clip.none, children: [
        Padding(
          padding: const EdgeInsets.all(14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            DefaultTextStyle.merge(
              style: FonteBloco.titulo.estilo(tamanho: 24 * k, cor: _tintaDossie, peso: FontWeight.w700, altura: 1.1),
              child: TextoRico(lerTexto(d['titulo']) ?? ''),
            ),
            const SizedBox(height: 4),
            Text(lerTexto(d['caso']) ?? '', style: FonteBloco.titulo.estilo(tamanho: 13 * k, cor: _tintaDossie)),
            const SizedBox(height: 18),
          ]),
        ),
        Positioned(
          right: 10,
          bottom: 8,
          child: Transform.rotate(
            angle: 8 * math.pi / 180,
            child: Opacity(
              opacity: .85,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(border: Border.all(color: _carimbo, width: 3)),
                child: Text(carimbo, style: FonteBloco.mono.estilo(tamanho: 14 / FonteBloco.mono.escala, cor: _carimbo, peso: FontWeight.w700)),
              ),
            ),
          ),
        ),
      ]),
    );

    return TemaBlocos.trocar(
      context,
      cores: CoresBlocos.claro,
      child: PaginaSimples(
        contexto: widget.contexto,
        fundo: (f) => ColoredBox(color: _mesa, child: f),
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 60),
        child: DefaultTextStyle(
          style: FonteBloco.titulo.estilo(tamanho: 14 * k, cor: _tintaDossie, altura: 1.35),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            capa,
            const SizedBox(height: 14),
            for (var i = 0; i < suspeitos.length; i++)
              Padding(padding: const EdgeInsets.only(bottom: 12), child: _Ficha(suspeitos[i], fora: _fora.contains(i), aoAlternar: () => _alternar(i, lerTexto(suspeitos[i]['nome']) ?? ''), k: k, semente: i + 1)),
            if (rodape.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: TextoRico(rodape, alinhar: TextAlign.center)),
          ]),
        ),
      ),
    );
  }
}

class _Ficha extends StatelessWidget {
  const _Ficha(this.s, {required this.fora, required this.aoAlternar, required this.k, required this.semente});
  final Map<String, Object?> s;
  final bool fora;
  final VoidCallback aoAlternar;
  final double k;
  final int semente;

  @override
  Widget build(BuildContext context) {
    final nome = lerTexto(s['nome']) ?? '';
    final dados = [for (final x in lerLista(s['dados'])) lerLista(x)];
    final nota = lerTexto(s['nota']) ?? '';
    return DecoratedBox(
      decoration: BoxDecoration(color: _fichaSuspeito, borderRadius: BorderRadius.circular(6), boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 8, offset: Offset(0, 3))]),
      child: LayoutBuilder(
        builder: (context, c) => Stack(clipBehavior: Clip.none, children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 200),
            opacity: fora ? .5 : 1,
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                SizedBox(width: 104, child: _Polaroid(nome: nome, pose: lerTexto(s['pose']), k: k)),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                    DefaultTextStyle.merge(style: const TextStyle(fontWeight: FontWeight.w700), child: TextoRico(nome, estilo: TextStyle(fontSize: 16 * k))),
                    const SizedBox(height: 2),
                    for (final linha in dados)
                      if (linha.length >= 2)
                        Padding(padding: const EdgeInsets.symmetric(vertical: 2), child: TextoRico('<b>${lerTexto(linha[0]) ?? ''}</b> ${lerTexto(linha[1]) ?? ''}')),
                    if (nota.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: DefaultTextStyle.merge(style: FonteBloco.mao.estilo(tamanho: 16 * k, cor: _tintaAzul, altura: 1.3), child: TextoRico(nota)),
                      ),
                    const SizedBox(height: 6),
                    BotaoDeBloco(fora ? 'Reabrir' : 'Descartar', aoTocar: aoAlternar, principal: false, pequeno: true, semente: semente),
                  ]),
                ),
              ]),
            ),
          ),
          if (fora)
            Positioned(
              left: c.maxWidth * .2,
              top: 46,
              child: IgnorePointer(
                child: Transform.rotate(
                  angle: -10 * math.pi / 180,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: const Color(0x66F7EDD0), border: Border.all(color: _carimbo, width: 3)),
                    child: Text('DESCARTADO', style: FonteBloco.mono.estilo(tamanho: 18 / FonteBloco.mono.escala, cor: _carimbo, peso: FontWeight.w700)),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

/// Foto instantânea presa com clipe, levemente torta.
class _Polaroid extends StatelessWidget {
  const _Polaroid({required this.nome, required this.pose, required this.k});
  final String nome;
  final String? pose;
  final double k;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 10),
        child: Transform.rotate(
          angle: -3 * math.pi / 180,
          child: Stack(clipBehavior: Clip.none, children: [
            Container(
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 2),
              decoration: const BoxDecoration(color: Color(0xFFFFFFFF), boxShadow: [BoxShadow(color: Color(0x4D000000), blurRadius: 6, offset: Offset(0, 2))]),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  height: 96,
                  width: double.infinity,
                  color: const Color(0xFFE5DAFF),
                  alignment: Alignment.bottomCenter,
                  child: FittedBox(fit: BoxFit.contain, alignment: Alignment.bottomCenter, child: figuraDaPose(context, pose, quem: nome, largura: 96)),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: FittedBox(fit: BoxFit.scaleDown, child: Text(nome, style: FonteBloco.mao.estilo(tamanho: 14 * k, cor: const Color(0xFF222222)))),
                ),
              ]),
            ),
            Positioned(
              top: -12,
              left: 0,
              right: 0,
              child: Center(child: Container(width: 16, height: 30, decoration: BoxDecoration(border: Border.all(color: const Color(0xFF888888), width: 3), borderRadius: BorderRadius.circular(8)))),
            ),
          ]),
        ),
      );
}
