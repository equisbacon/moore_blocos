import 'dart:math' as math;

import '../../modelo/valores.dart';

const tiposDeGrafico = ['linha', 'area', 'barras', 'barrasH', 'empilhadas', 'pizza', 'rosca', 'dispersao', 'radar', 'histograma'];
const estilosDeGrafico = ['limpo', 'caderno', 'quadro', 'xkcd'];

/// Um ponto: x (número ou rótulo) e y.
typedef Ponto = (Object x, double y);

class SerieDeGrafico {
  const SerieDeGrafico(this.nome, this.pontos);
  final String nome;
  final List<Ponto> pontos;
}

class AnotacaoDeGrafico {
  const AnotacaoDeGrafico({required this.x, required this.y, required this.texto, this.dx = 0, this.dy, this.curva});
  final Object x;
  final double y;
  final String texto;
  final double dx;
  final double? dy, curva;
}

/// Dados do bloco `grafico`, já lidos do JSON.
class DadosDoGrafico {
  const DadosDoGrafico({
    this.tipo = 'linha',
    this.estilo = 'limpo',
    this.series = const [],
    this.titulo,
    this.eixoX,
    this.eixoY,
    this.unidade,
    this.suave = false,
    this.marcadores = false,
    this.tendencia = false,
    this.inicioEmZero = true,
    this.max,
    this.centro,
    this.anotacoes = const [],
    this.valores,
    this.faixas = 6,
    this.nome,
  });

  final String tipo, estilo;
  final List<SerieDeGrafico> series;
  final String? titulo, eixoX, eixoY, unidade, centro, nome;
  final bool suave, marcadores, tendencia, inicioEmZero;
  final double? max;
  final List<AnotacaoDeGrafico> anotacoes;
  final List<double>? valores;
  final int faixas;

  factory DadosDoGrafico.deJson(Map<String, Object?> m) {
    Object x(Object? v) => v is num ? v.toDouble() : (v ?? '');
    final tipo = lerTexto(m['tipo']) ?? 'linha';
    final estilo = lerTexto(m['estilo']) ?? 'limpo';
    // Na dispersão o x precisa ser número: rótulo vira a posição do ponto.
    List<Ponto> numerico(List<Ponto> ps) => [for (var i = 0; i < ps.length; i++) (ps[i].$1 is num ? ps[i].$1 : i.toDouble(), ps[i].$2)];
    return DadosDoGrafico(
      tipo: tiposDeGrafico.contains(tipo) ? tipo : 'linha',
      estilo: estilosDeGrafico.contains(estilo) ? estilo : 'limpo',
      series: [
        for (final s in lerLista(m['series']))
          SerieDeGrafico(lerTexto(lerMapa(s)['nome']) ?? '', () {
            final ps = <Ponto>[
              for (final p in lerLista(lerMapa(s)['pontos']))
                if (p is List && p.length >= 2 && lerNumero(p[1]) != null) (x(p[0]), lerNumero(p[1])!),
            ];
            return tipo == 'dispersao' ? numerico(ps) : ps;
          }()),
      ],
      titulo: lerTexto(m['titulo']),
      eixoX: lerTexto(m['eixoX']),
      eixoY: lerTexto(m['eixoY']),
      unidade: lerTexto(m['unidade']),
      suave: lerBool(m['suave']),
      marcadores: lerBool(m['marcadores']),
      tendencia: lerBool(m['tendencia']),
      inicioEmZero: lerBool(m['inicioEmZero'], true),
      max: lerNumero(m['max']),
      centro: lerTexto(m['centro']),
      anotacoes: [
        for (final a in lerLista(m['anotacoes']))
          if (lerNumero(lerMapa(a)['y']) != null)
            AnotacaoDeGrafico(
              x: x(lerMapa(a)['x']),
              y: lerNumero(lerMapa(a)['y'])!,
              texto: lerTexto(lerMapa(a)['texto']) ?? '',
              dx: lerNumero(lerMapa(a)['dx']) ?? 0,
              dy: lerNumero(lerMapa(a)['dy']),
              curva: lerNumero(lerMapa(a)['curva']),
            ),
      ],
      valores: m['valores'] is List ? [for (final v in lerLista(m['valores'])) ?lerNumero(v)] : null,
      faixas: (lerInteiro(m['faixas']) ?? 6).clamp(1, 40),
      nome: lerTexto(m['nome']),
    );
  }

  bool get pizza => tipo == 'pizza' || tipo == 'rosca';

  /// Séries efetivas: o histograma com `valores` vira uma série de faixas.
  List<SerieDeGrafico> get serieEfetiva {
    if (tipo == 'histograma' && valores != null && valores!.isNotEmpty) {
      final v = valores!;
      final mn = v.reduce(math.min), mx = v.reduce(math.max);
      final n = faixas;
      final w = (mx - mn) / n == 0 ? 1.0 : (mx - mn) / n;
      final cont = List.filled(n, 0);
      for (final e in v) {
        cont[math.min(n - 1, ((e - mn) / w).floor())]++;
      }
      String f(double a) => _fmt(a);
      return [
        SerieDeGrafico(nome ?? 'frequência', [for (var i = 0; i < n; i++) ('${f(mn + i * w)}-${f(mn + (i + 1) * w)}', cont[i].toDouble())]),
      ];
    }
    return series;
  }

  bool get temDados => serieEfetiva.isNotEmpty && serieEfetiva.first.pontos.isNotEmpty;
}

String _fmt(double v) {
  var s = v.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  return s.replaceAll('.', ',');
}
