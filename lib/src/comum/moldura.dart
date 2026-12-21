import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart';

import '../tema/tema_blocos.dart';

/// Estilos de borda do catálogo.
enum EstiloBorda { solida, tracejada, pontilhada, dupla, mao, nenhuma }

EstiloBorda estiloBordaDe(String? s) => switch (s) {
      'tracejada' || 'dashed' => EstiloBorda.tracejada,
      'pontilhada' || 'dotted' => EstiloBorda.pontilhada,
      'dupla' || 'double' => EstiloBorda.dupla,
      'mao' || 'mão' => EstiloBorda.mao,
      'nenhuma' || 'none' => EstiloBorda.nenhuma,
      _ => EstiloBorda.solida,
    };

/// Semente estável a partir de um id, para caixas vizinhas tremerem diferente.
int sementeDe(String id) {
  var h = 7;
  for (final c in id.codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  return 1 + h % 997;
}

/// Traço de mão vale aqui? `tunes.traco` do bloco ganha do tema.
class TracoDoBloco extends InheritedWidget {
  const TracoDoBloco({super.key, required this.mao, required super.child});
  final bool mao;

  static bool de(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<TracoDoBloco>()?.mao ?? TemaBlocos.rascunhoDe(context);

  /// O bloco pediu `traco: mao` no JSON (e não só herdou do tema). Blocos
  /// sem moldura própria (fórmula simples) ganham um quadro à mão.
  static bool pedidoMao(BuildContext context) => context.dependOnInheritedWidgetOfExactType<TracoDoBloco>()?.mao ?? false;

  @override
  bool updateShouldNotify(TracoDoBloco old) => mao != old.mao;
}

/// Caixa com fundo, borda e sombra. Com [rascunho], a borda sólida (ou
/// `mao`) e o fundo saem tremidos, como desenho à mão; as outras bordas
/// ficam com o desenho delas.
class Moldura extends StatelessWidget {
  const Moldura({
    super.key,
    this.child,
    this.fundo,
    this.borda,
    this.larguraBorda = 2,
    this.estilo = EstiloBorda.solida,
    this.raio = 14,
    this.padding,
    this.sombraSuave = false,
    this.sombraDura,
    this.sombraColada = false,
    this.hachura,
    this.rascunho,
    this.semente = 1,
  });

  final Widget? child;
  final Color? fundo;
  final Color? borda;
  final double larguraBorda;
  final EstiloBorda estilo;
  final double raio;
  final EdgeInsetsGeometry? padding;
  final bool sombraSuave;

  /// Cor da sombra dura (deslocada 6, 6, sem desfoque).
  final Color? sombraDura;
  final bool sombraColada;
  final Color? hachura;

  /// Null segue o bloco ([TracoDoBloco]).
  final bool? rascunho;
  final int semente;

  @override
  Widget build(BuildContext context) {
    final mao = estilo == EstiloBorda.mao || ((rascunho ?? TracoDoBloco.de(context)) && (estilo == EstiloBorda.solida || estilo == EstiloBorda.nenhuma));
    final cor = estilo == EstiloBorda.nenhuma ? null : borda;
    Widget caixa;
    if (mao && (fundo != null || cor != null || hachura != null)) {
      caixa = CaixaRascunho(
        fundo: fundo,
        cor: cor,
        hachura: hachura,
        raio: raio,
        traco: cor == null ? 1.5 : larguraBorda * .9,
        padding: padding,
        semente: semente,
        child: child,
      );
      if (sombraDura != null) {
        caixa = Stack(clipBehavior: Clip.none, children: [
          Positioned.fill(
            child: Transform.translate(
              offset: const Offset(6, 6),
              child: CaixaRascunho(fundo: sombraDura, raio: raio, semente: semente + 3),
            ),
          ),
          caixa,
        ]);
      }
    } else {
      final sombras = <BoxShadow>[
        if (sombraSuave) const BoxShadow(color: Color(0x30000000), blurRadius: 24, offset: Offset(0, 8)),
        if (sombraColada) const BoxShadow(color: Color(0x40000000), offset: Offset(0, 2)),
        if (sombraDura != null) BoxShadow(color: sombraDura!, offset: const Offset(6, 6)),
      ];
      final simples = cor != null && (estilo == EstiloBorda.solida || estilo == EstiloBorda.dupla || estilo == EstiloBorda.mao);
      final desenhaBorda = cor != null && (!simples || estilo == EstiloBorda.dupla);
      caixa = DecoratedBox(
        decoration: BoxDecoration(
          color: fundo,
          borderRadius: BorderRadius.circular(raio),
          border: simples && estilo != EstiloBorda.dupla ? Border.all(color: cor, width: larguraBorda) : null,
          boxShadow: sombras.isEmpty ? null : sombras,
        ),
        child: CustomPaint(
          foregroundPainter: desenhaBorda || hachura != null
              ? _PintaBorda(cor: cor ?? const Color(0x00000000), largura: larguraBorda, estilo: desenhaBorda ? estilo : EstiloBorda.nenhuma, raio: raio, hachura: hachura)
              : null,
          child: Padding(padding: padding ?? EdgeInsets.zero, child: child),
        ),
      );
      return caixa;
    }
    if (sombraSuave || sombraColada) {
      caixa = DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(raio),
          boxShadow: [
            if (sombraSuave) const BoxShadow(color: Color(0x26000000), blurRadius: 24, offset: Offset(0, 8)),
            if (sombraColada) const BoxShadow(color: Color(0x40000000), offset: Offset(0, 2)),
          ],
        ),
        child: caixa,
      );
    }
    return caixa;
  }
}

class _PintaBorda extends CustomPainter {
  _PintaBorda({required this.cor, required this.largura, required this.estilo, required this.raio, this.hachura});

  final Color cor;
  final double largura, raio;
  final EstiloBorda estilo;
  final Color? hachura;

  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(largura / 2);
    final rr = RRect.fromRectAndRadius(r, Radius.circular(math.max(0, raio - largura / 2)));
    if (hachura != null) {
      canvas.save();
      canvas.clipRRect(rr);
      final p = Paint()
        ..color = hachura!
        ..strokeWidth = 1.2;
      for (var x = -size.height; x < size.width; x += 7) {
        canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), p);
      }
      canvas.restore();
    }
    if (estilo == EstiloBorda.nenhuma || largura <= 0) return;
    final p = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = largura;
    switch (estilo) {
      case EstiloBorda.dupla:
        final fino = largura / 3;
        p.strokeWidth = math.max(1, fino);
        canvas.drawRRect(rr, p);
        canvas.drawRRect(rr.deflate(largura), p);
      case EstiloBorda.tracejada || EstiloBorda.pontilhada:
        final ponto = estilo == EstiloBorda.pontilhada;
        p.strokeCap = ponto ? StrokeCap.round : StrokeCap.butt;
        final traco = ponto ? 0.01 : largura * 3;
        final vao = ponto ? largura * 2 : largura * 2.2;
        for (final m in (Path()..addRRect(rr)).computeMetrics()) {
          var d = 0.0;
          while (d < m.length) {
            canvas.drawPath(m.extractPath(d, math.min(m.length, d + traco)), p);
            d += traco + vao;
          }
        }
      default:
        canvas.drawRRect(rr, p);
    }
  }

  @override
  bool shouldRepaint(_PintaBorda o) => o.cor != cor || o.largura != largura || o.estilo != estilo || o.raio != raio || o.hachura != hachura;
}

/// Linha tracejada horizontal (separadores, checklist).
class LinhaTracejada extends StatelessWidget {
  const LinhaTracejada({super.key, required this.cor, this.espessura = 1, this.traco = 5, this.vao = 4});
  final Color cor;
  final double espessura, traco, vao;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size(double.infinity, espessura), painter: _PintaTracejado(cor, espessura, traco, vao));
}

class _PintaTracejado extends CustomPainter {
  _PintaTracejado(this.cor, this.espessura, this.traco, this.vao);
  final Color cor;
  final double espessura, traco, vao;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = cor
      ..strokeWidth = espessura;
    for (var x = 0.0; x < size.width; x += traco + vao) {
      canvas.drawLine(Offset(x, espessura / 2), Offset(math.min(size.width, x + traco), espessura / 2), p);
    }
  }

  @override
  bool shouldRepaint(_PintaTracejado o) => o.cor != cor || o.espessura != espessura;
}

/// Fita adesiva amarela translúcida (post-it, fita, polaroid).
class FitaAdesiva extends StatelessWidget {
  const FitaAdesiva({super.key, this.largura = 70, this.altura = 22, this.giro = 0, this.cor = const Color(0xB3F1C24A)});
  final double largura, altura, giro;
  final Color cor;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: giro * math.pi / 180,
        child: CustomPaint(size: Size(largura, altura), painter: _PintaFita(cor)),
      );
}

class _PintaFita extends CustomPainter {
  _PintaFita(this.cor);
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    // Bordas serrilhadas nas pontas, como fita rasgada com a mão.
    final p = Path()..moveTo(0, 0);
    p.lineTo(size.width, 0);
    for (var y = 0.0; y <= size.height; y += size.height / 4) {
      p.lineTo(size.width - (y / size.height * 4).round().isEven.toInt() * 3, y);
    }
    p.lineTo(0, size.height);
    for (var y = size.height; y >= 0; y -= size.height / 4) {
      p.lineTo((y / size.height * 4).round().isOdd.toInt() * 3, y);
    }
    p.close();
    canvas.drawPath(p, Paint()..color = cor);
  }

  @override
  bool shouldRepaint(_PintaFita o) => o.cor != cor;
}

extension on bool {
  int toInt() => this ? 1 : 0;
}

/// Filtro sépia (moldura antiga, papel velho).
const filtroSepia = ui.ColorFilter.matrix(<double>[
  .393 * .7 + .3, .769 * .7, .189 * .7, 0, 0,
  .349 * .7, .686 * .7 + .3, .168 * .7, 0, 0,
  .272 * .7, .534 * .7, .131 * .7 + .3, 0, 0,
  0, 0, 0, 1, 0,
]);
