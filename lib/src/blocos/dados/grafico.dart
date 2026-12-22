import 'package:flutter/widgets.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;

import '../../comum/numeros.dart';
import '../../modelo/bloco.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';
import 'grafico_modelo.dart';
import 'grafico_pintor.dart';

export 'grafico_modelo.dart' show tiposDeGrafico, estilosDeGrafico;

class DefGrafico extends DefinicaoDeBloco {
  const DefGrafico();
  @override
  String get tipo => 'grafico';
  @override
  String get nome => 'Gráfico';
  @override
  String get grupo => 'Dados';
  @override
  String get descricao => 'Dez tipos de gráfico e quatro estilos (limpo, caderno, quadro e xkcd, o de traço de mão). Dica ao tocar, legenda, tabela alternativa e anotações com seta.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('tipo', TipoDeCampo.opcao, padrao: 'linha', opcoes: tiposDeGrafico),
        ParametroDeBloco('series', TipoDeCampo.lista, nota: '{nome, pontos:[x,y][]}[]; pizza e rosca: [nome, valor]; radar: [eixo, valor]'),
        ParametroDeBloco('titulo', TipoDeCampo.texto),
        ParametroDeBloco('eixoX', TipoDeCampo.texto),
        ParametroDeBloco('eixoY', TipoDeCampo.texto),
        ParametroDeBloco('unidade', TipoDeCampo.texto),
        ParametroDeBloco('estilo', TipoDeCampo.opcao, padrao: 'limpo', opcoes: estilosDeGrafico, nota: 'xkcd: traço tremido e fonte de mão'),
        ParametroDeBloco('suave', TipoDeCampo.bool, padrao: false, nota: 'linha e área'),
        ParametroDeBloco('marcadores', TipoDeCampo.bool, padrao: false, nota: 'linha e área'),
        ParametroDeBloco('tendencia', TipoDeCampo.bool, padrao: false, nota: 'dispersão: reta de ajuste'),
        ParametroDeBloco('inicioEmZero', TipoDeCampo.bool, padrao: true, nota: 'false corta o eixo (marca "eixo cortado")'),
        ParametroDeBloco('max', TipoDeCampo.numero, nota: 'radar: máximo'),
        ParametroDeBloco('centro', TipoDeCampo.texto, nota: 'rosca: texto no meio'),
        ParametroDeBloco('anotacoes', TipoDeCampo.lista, nota: '{x, y, texto, dx?, dy?, curva?}[]'),
        ParametroDeBloco('valores', TipoDeCampo.lista, nota: 'histograma: valores soltos'),
        ParametroDeBloco('faixas', TipoDeCampo.numero, padrao: 6, nota: 'histograma: número de faixas'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => Grafico(dados: DadosDoGrafico.deJson(b.dados));
}

class Grafico extends StatefulWidget {
  const Grafico({super.key, required this.dados});
  final DadosDoGrafico dados;

  @override
  State<Grafico> createState() => _GraficoState();
}

class _GraficoState extends State<Grafico> {
  final _alvos = AlvosDoGrafico();
  int? _sel;
  Offset? _ponteiro;
  bool _tabela = false;

  void _tocarEm(Offset p, {bool alternar = false}) {
    int? achou;
    final l = _alvos.lista;
    // Do último para o primeiro: o que foi desenhado por cima ganha o toque.
    for (var i = l.length - 1; i >= 0; i--) {
      if (l[i].acerta(p)) {
        achou = i;
        break;
      }
    }
    setState(() {
      _sel = alternar && achou == _sel ? null : achou;
      _ponteiro = p;
    });
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.dados;
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final e = EstiloDoGrafico.de(d.estilo, c);
    if (!d.temDados) {
      return Text('Gráfico sem dados.', style: FonteBloco.leitura.estilo(tamanho: corpo * .9, cor: c.suave));
    }
    final S = d.serieEfetiva;
    final itensLegenda = d.pizza ? [for (final p in S.first.pontos) '${p.$1}'] : (S.length > 1 ? [for (final s in S) s.nome] : <String>[]);

    TextStyle titulo() => e.xkcd
        ? FonteBloco.falaReserva.estilo(tamanho: corpo * 1.18, cor: e.tinta)
        : e.caderno
            ? FonteBloco.caneta.estilo(tamanho: corpo * 1.05, cor: e.tinta, peso: FontWeight.w700)
            : e.quadro
                ? FonteBloco.mao.estilo(tamanho: corpo * 1.0, cor: e.tinta, peso: FontWeight.w700)
                : FonteBloco.titulo.estilo(tamanho: corpo, cor: e.tinta, peso: FontWeight.w700);

    final legenda = itensLegenda.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Wrap(spacing: 14, runSpacing: 4, children: [
              for (var i = 0; i < itensLegenda.length; i++)
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Container(width: 12, height: 12, decoration: BoxDecoration(color: e.paleta[i % 6], borderRadius: BorderRadius.circular(3))),
                  const SizedBox(width: 6),
                  Text(itensLegenda[i], style: e.fonte.estilo(tamanho: e.xkcd ? corpo * .95 : e.fs + 1.5, cor: e.tinta)),
                ]),
            ]),
          );

    final corpoDoGrafico = LayoutBuilder(builder: (context, caixa) {
      final w = caixa.maxWidth < 260 ? 260.0 : caixa.maxWidth;
      final h = alturaDoGrafico(d, w);
      return SizedBox(
        height: h,
        child: MouseRegion(
          onHover: (ev) {
            if (ev.kind == PointerDeviceKind.mouse) _tocarEm(ev.localPosition);
          },
          onExit: (_) => setState(() => _sel = null),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: (t) => _tocarEm(t.localPosition, alternar: true),
            onPanUpdate: (t) => _tocarEm(t.localPosition),
            child: CustomPaint(
              size: Size(w, h),
              painter: PintorDoGrafico(d: d, e: e, alvos: _alvos, selecionado: _sel, ponteiro: _ponteiro),
            ),
          ),
        ),
      );
    });

    final tabela = _tabelaAlternativa(d, S, e, corpo);
    Widget miolo = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (d.titulo != null && d.titulo!.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: TextoRico(d.titulo, alinhar: e.xkcd ? TextAlign.center : TextAlign.left, estilo: titulo()),
        ),
      ?legenda,
      corpoDoGrafico,
      const SizedBox(height: 4),
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => setState(() => _tabela = !_tabela),
        child: Semantics(
          button: true,
          expanded: _tabela,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text('${_tabela ? '▾' : '▸'} Ver como tabela', style: FonteBloco.leitura.estilo(tamanho: corpo * .82, cor: e.tinta.withValues(alpha: .85), peso: FontWeight.w600)),
          ),
        ),
      ),
      if (_tabela) tabela,
    ]);

    miolo = Semantics(
      container: true,
      label: d.titulo ?? 'gráfico de ${d.tipo}',
      child: miolo,
    );
    if (e.fundo == null) return miolo;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: e.fundo,
        borderRadius: BorderRadius.circular(e.quadro ? 10 : (e.caderno ? 6 : 10)),
        border: e.quadro ? Border.all(color: const Color(0xFF8A5A33), width: 8) : null,
      ),
      child: Stack(children: [
        if (e.caderno) Positioned.fill(child: CustomPaint(painter: _PautaQuadriculada(e.grade))),
        Padding(padding: const EdgeInsets.all(10), child: miolo),
      ]),
    );
  }

  Widget _tabelaAlternativa(DadosDoGrafico d, List<SerieDeGrafico> S, EstiloDoGrafico e, double corpo) {
    final st = FonteBloco.leitura.estilo(tamanho: corpo * .84, cor: e.tinta);
    final stCab = st.copyWith(fontWeight: FontWeight.w700);
    final List<List<String>> linhas;
    String v(Object x) => x is num ? formatarNumero(x) : '$x';
    if (d.pizza) {
      linhas = [
        [d.eixoX ?? 'categoria', 'valor'],
        for (final p in S.first.pontos) [v(p.$1), formatarNumero(p.$2)],
      ];
    } else {
      linhas = [
        [d.eixoX ?? '', for (final s in S) s.nome],
        for (var i = 0; i < S.first.pontos.length; i++) [v(S.first.pontos[i].$1), for (final s in S) i < s.pontos.length ? formatarNumero(s.pontos[i].$2) : ''],
      ];
    }
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Table(
        defaultColumnWidth: const IntrinsicColumnWidth(),
        border: TableBorder(horizontalInside: BorderSide(color: e.tinta.withValues(alpha: .2))),
        children: [
          for (var i = 0; i < linhas.length; i++)
            TableRow(children: [
              for (final cel in linhas[i]) Padding(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3), child: Text(cel, style: i == 0 ? stCab : st)),
            ]),
        ],
      ),
    );
  }
}

class _PautaQuadriculada extends CustomPainter {
  _PautaQuadriculada(this.cor);
  final Color cor;

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = cor
      ..strokeWidth = 1;
    for (var x = 19.0; x < s.width; x += 20) {
      canvas.drawLine(Offset(x, 0), Offset(x, s.height), p);
    }
    for (var y = 19.0; y < s.height; y += 20) {
      canvas.drawLine(Offset(0, y), Offset(s.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_PautaQuadriculada o) => o.cor != cor;
}
