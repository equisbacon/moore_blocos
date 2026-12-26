import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../comum/moldura.dart' show sementeDe;
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

const estilosDeTabela = ['simples', 'listrada', 'caderno', 'compara'];

class DefTabela extends DefinicaoDeBloco {
  const DefTabela();
  @override
  String get tipo => 'tabela';
  @override
  String get nome => 'Tabela';
  @override
  String get grupo => 'Dados';
  @override
  String get descricao => 'Tabela com destaque de linha. Células true/false viram "sim/não" coloridos no estilo comparação.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('cabecalho', TipoDeCampo.lista, nota: 'texto[]'),
        ParametroDeBloco('linhas', TipoDeCampo.lista, obrigatorio: true, nota: '(texto|bool)[][]'),
        ParametroDeBloco('estilo', TipoDeCampo.opcao, padrao: 'simples', opcoes: estilosDeTabela),
        ParametroDeBloco('destacar', TipoDeCampo.lista, nota: 'índices das linhas em destaque'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => Tabela(
        cabecalho: [for (final h in lerLista(b['cabecalho'])) lerTexto(h) ?? ''],
        linhas: [for (final l in lerLista(b['linhas'])) lerLista(l)],
        estilo: lerTexto(b['estilo']) ?? 'simples',
        destacar: {for (final i in lerLista(b['destacar'])) ?lerInteiro(i)},
        semente: sementeDe(b.id),
      );
}

class Tabela extends StatelessWidget {
  const Tabela({super.key, this.cabecalho = const [], required this.linhas, this.estilo = 'simples', this.destacar = const {}, this.semente = 1});
  final List<String> cabecalho;
  final List<List<Object?>> linhas;
  final String estilo;
  final Set<int> destacar;
  final int semente;

  static const _papel = Color(0xFFFDFCF4), _tintaCaderno = Color(0xFF203040), _azulCaderno = Color(0xFF9CC3E8), _vermelhoCaderno = Color(0xFFC0392B);

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final st = estilosDeTabela.contains(estilo) ? estilo : 'simples';
    final colunas = math.max(cabecalho.length, linhas.fold<int>(0, (m, l) => math.max(m, l.length)));
    if (colunas == 0) return const SizedBox.shrink();
    String celula(List<Object?> l, int i) => i >= l.length ? '' : (l[i] is bool ? ((l[i] as bool) ? 'sim' : 'não') : (lerTexto(l[i]) ?? ''));
    // Largura de cada coluna proporcional ao maior texto dela (com piso).
    final pesos = [
      for (var i = 0; i < colunas; i++)
        (math.max(i < cabecalho.length ? cabecalho[i].length : 0, linhas.fold<int>(0, (m, l) => math.max(m, celula(l, i).length))) + 8).clamp(12, 26),
    ];
    final soma = pesos.fold<int>(0, (a, b) => a + b);
    final cad = st == 'caderno';
    final base = cad ? FonteBloco.caneta : FonteBloco.leitura;
    final tamanho = cad ? corpo : corpo * .94;
    final tinta = cad ? _tintaCaderno : c.tinta;
    final linhaCor = cad ? _azulCaderno : c.linha;

    Widget texto(Object? v, int col, {required bool cab, required bool hl}) {
      final bool? sn = v is bool ? v : null;
      final s = sn != null ? (sn ? 'sim' : 'não') : (lerTexto(v) ?? '');
      Color cor = tinta;
      var peso = cab ? FontWeight.w700 : (hl ? FontWeight.w700 : FontWeight.w400);
      if (cab && st == 'listrada') cor = const Color(0xFFFFFFFF);
      if (cab && cad) cor = _vermelhoCaderno;
      if (st == 'compara' && sn != null) {
        cor = sn ? c.okBorda : c.vermelho;
        peso = FontWeight.w700;
      }
      final centro = st == 'compara' && col > 0;
      return Padding(
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: cad ? 4 : 8),
        child: TextoRico(s, alinhar: centro ? TextAlign.center : TextAlign.left, estilo: base.estilo(tamanho: cab && st == 'compara' ? tamanho * .94 : tamanho, cor: cor, peso: peso)),
      );
    }

    Widget linha(List<Object?> dados, {required bool cab, required int idx}) {
      final hl = !cab && destacar.contains(idx);
      final par = !cab && idx.isOdd; // linhas pares do CSS (2ª, 4ª...) = índices ímpares
      Color? fundo;
      if (cab && st == 'listrada') fundo = c.roxo;
      if (!cab && st == 'listrada' && par) fundo = c.narracao;
      if (hl) fundo = c.amarelo.withValues(alpha: .35);
      return CustomPaint(
        painter: _PintorDaLinha(
          estilo: st,
          cab: cab,
          primeiraDoCorpo: !cab && idx == 0,
          ultima: !cab && idx == linhas.length - 1,
          fundo: fundo,
          tinta: tinta,
          linha: linhaCor,
          pesos: pesos,
          semente: semente + idx * 7 + (cab ? 3 : 0),
        ),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          for (var i = 0; i < colunas; i++) Expanded(flex: pesos[i], child: texto(i < dados.length ? dados[i] : '', i, cab: cab, hl: hl)),
        ]),
      );
    }

    Widget miolo = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (cabecalho.isNotEmpty) linha(cabecalho, cab: true, idx: -1),
      for (var i = 0; i < linhas.length; i++) linha(linhas[i], cab: false, idx: i),
    ]);
    if (st == 'listrada') miolo = ClipRRect(borderRadius: BorderRadius.circular(12), child: miolo);
    if (cad) miolo = ColoredBox(color: _papel, child: Padding(padding: const EdgeInsets.all(3), child: miolo));
    return LayoutBuilder(builder: (context, caixa) {
      final minimo = colunas * 92.0 + (soma > 0 ? 0 : 0);
      if (caixa.maxWidth >= minimo) return Semantics(container: true, child: miolo);
      return SingleChildScrollView(scrollDirection: Axis.horizontal, child: SizedBox(width: minimo, child: miolo));
    });
  }
}

class _PintorDaLinha extends CustomPainter {
  _PintorDaLinha({required this.estilo, required this.cab, required this.primeiraDoCorpo, required this.ultima, required this.fundo, required this.tinta, required this.linha, required this.pesos, required this.semente});
  final String estilo;
  final bool cab, primeiraDoCorpo, ultima;
  final Color? fundo;
  final Color tinta, linha;
  final List<int> pesos;
  final int semente;

  Path _mao(Offset a, Offset b, math.Random r, double amp) {
    final p = Path()..moveTo(a.dx, a.dy);
    final d = b - a;
    final n = math.max(2, (d.distance / 18).round());
    final nx = d.distance == 0 ? 0.0 : -d.dy / d.distance, ny = d.distance == 0 ? 0.0 : d.dx / d.distance;
    final arco = (r.nextDouble() - .5) * 2.4;
    for (var i = 1; i <= n; i++) {
      final t = i / n;
      final tr = i == n ? (r.nextDouble() - .5) * amp : (r.nextDouble() - .5) * 2 * amp + math.sin(math.pi * t) * arco;
      p.lineTo(a.dx + d.dx * t + nx * tr, a.dy + d.dy * t + ny * tr);
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (fundo != null) canvas.drawRect(Offset.zero & size, Paint()..color = fundo!);
    final w = size.width, h = size.height;
    final soma = pesos.fold<int>(0, (a, b) => a + b);
    final xs = <double>[];
    var acc = 0.0;
    for (final p in pesos) {
      acc += p / soma * w;
      xs.add(acc);
    }
    final p1 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    switch (estilo) {
      case 'simples':
        if (cab) {
          canvas.drawLine(Offset(0, h - 1.5), Offset(w, h - 1.5), p1..color = tinta..strokeWidth = 3);
        } else {
          canvas.drawLine(Offset(0, h - .5), Offset(w, h - .5), p1..color = linha..strokeWidth = 1);
        }
      case 'compara':
        if (!cab) canvas.drawLine(Offset(0, h - .5), Offset(w, h - .5), p1..color = linha..strokeWidth = 1);
      case 'caderno':
        final r = math.Random(semente);
        final i = primeiraDoCorpo;
        // Régua de cima de cada linha; a primeira do corpo é vermelha e grossa.
        if (!cab) {
          canvas.drawPath(_mao(Offset(0, 0), Offset(w, 0), r, 1.1), p1..color = i ? const Color(0xFFC0392B) : linha..strokeWidth = i ? 2.8 : 1.3);
        } else {
          canvas.drawPath(_mao(Offset(0, 0), Offset(w, 0), r, 1.1), p1..color = linha..strokeWidth = 1.3);
        }
        if (ultima) canvas.drawPath(_mao(Offset(0, h), Offset(w, h), r, 1.1), p1..color = linha..strokeWidth = 1.3);
        canvas.drawPath(_mao(Offset(0, 0), Offset(0, h), r, 1.1), p1..color = linha..strokeWidth = 1.3);
        canvas.drawPath(_mao(Offset(w, 0), Offset(w, h), r, 1.1), p1..color = linha..strokeWidth = 1.3);
        for (var k = 0; k < xs.length - 1; k++) {
          canvas.drawPath(_mao(Offset(xs[k], 0), Offset(xs[k], h), r, 1.1), p1..color = linha..strokeWidth = 1.2);
        }
    }
  }

  @override
  bool shouldRepaint(_PintorDaLinha o) => o.estilo != estilo || o.fundo != fundo || o.tinta != tinta || o.linha != linha || o.ultima != ultima || o.semente != semente;
}
