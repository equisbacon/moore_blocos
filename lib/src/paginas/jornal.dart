import 'package:flutter/widgets.dart';

import '../blocos/texto/paragrafo.dart';
import '../comum/ilustracoes.dart';
import '../modelo/licao.dart';
import '../modelo/valores.dart';
import '../registro/definicao.dart';
import '../tema/cores_blocos.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';
import '../texto/analisador.dart';
import '../texto/texto_rico.dart';
import 'definicao.dart';

const _tinta = Color(0xFF1D1A14);
const _papel = Color(0xFFF3EEDF);
const _regua = Color(0xFFB9AE92);

/// Página de jornal antigo: cabeçalho gótico, manchete, gravura, duas
/// colunas e classificados.
class DefJornal extends DefinicaoDePagina {
  const DefJornal();

  @override
  String get tipo => 'jornal';
  @override
  String get nome => 'Jornal';
  @override
  String get subtitulo => 'primeira página';
  @override
  String get descricao => 'Nome gótico, edição e preço, manchete, linha fina, gravura com legenda, texto em duas colunas e classificados.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('jornal', TipoDeCampo.texto, obrigatorio: true, nota: 'nome do jornal'),
        ParametroDeBloco('edicao', TipoDeCampo.texto),
        ParametroDeBloco('data', TipoDeCampo.texto),
        ParametroDeBloco('preco', TipoDeCampo.texto),
        ParametroDeBloco('manchete', TipoDeCampo.textoRico, obrigatorio: true),
        ParametroDeBloco('linhaFina', TipoDeCampo.textoRico),
        ParametroDeBloco('gravura', TipoDeCampo.asset, nota: 'ilustração do catálogo ("tree") ou arquivo'),
        ParametroDeBloco('legenda', TipoDeCampo.texto),
        ParametroDeBloco('paragrafos', TipoDeCampo.lista, nota: 'texto rico[]'),
        ParametroDeBloco('classificado', TipoDeCampo.textoRico),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => _Jornal(pagina: pagina, contexto: contexto);
}

CoresBlocos _paleta() => CoresBlocos.claro.copiar(
      fundo: _papel,
      tinta: _tinta,
      suave: const Color(0xFF4A4333),
      cartao: const Color(0xFFFBF8EE),
      linha: _regua,
      narracao: const Color(0xFFE8E0C8),
      roxoTexto: const Color(0xFF5C1A14),
    );

class _Jornal extends StatelessWidget {
  const _Jornal({required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  Widget build(BuildContext context) {
    final d = pagina.dados;
    final corpo = TemaBlocos.tamanhoDe(context);
    final k = corpo / 17;
    final texto = FonteBloco.jornalTexto.estilo(tamanho: 15 * k, cor: _tinta, altura: 1.38);
    final paragrafos = [for (final p in lerLista(d['paragrafos'])) lerTexto(p) ?? ''];
    final gravura = d['gravura'];
    final legenda = lerTexto(d['legenda']) ?? '';
    final classificado = lerTexto(d['classificado']) ?? '';
    final fino = FonteBloco.jornalTexto.estilo(tamanho: 11.5, cor: _tinta).copyWith(letterSpacing: .7);

    Widget meta(String t) => Text(t.toUpperCase(), style: fino);
    final conteudo = DefaultTextStyle(
      style: texto,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(0, 6, 0, 4),
          child: Text(lerTexto(d['jornal']) ?? '', textAlign: TextAlign.center, style: FonteBloco.jornalNome.estilo(tamanho: 36 * k, cor: _tinta, altura: 1.1)),
        ),
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(vertical: 3),
          decoration: const BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: _tinta))),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 10,
            children: [meta(lerTexto(d['edicao']) ?? ''), meta(lerTexto(d['data']) ?? ''), meta(lerTexto(d['preco']) ?? '')],
          ),
        ),
        DefaultTextStyle.merge(
          style: FonteBloco.jornalTitulo.estilo(tamanho: 30 * k, cor: _tinta, peso: FontWeight.w700, altura: 1.05),
          textAlign: TextAlign.center,
          child: TextoRico(lerTexto(d['manchete']) ?? '', alinhar: TextAlign.center),
        ),
        if ((lerTexto(d['linhaFina']) ?? '').isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 6, bottom: 10),
            padding: const EdgeInsets.only(bottom: 8),
            decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _regua))),
            child: DefaultTextStyle.merge(
              style: FonteBloco.jornalTexto.estilo(tamanho: 17 * k, cor: _tinta, altura: 1.3).copyWith(fontStyle: FontStyle.italic),
              child: TextoRico(lerTexto(d['linhaFina']), alinhar: TextAlign.center),
            ),
          )
        else
          const SizedBox(height: 10),
        if (gravura != null)
          Container(
            margin: const EdgeInsets.only(top: 0, bottom: 10),
            padding: const EdgeInsets.all(4),
            decoration: const BoxDecoration(color: Color(0xFFFFFFFF), border: Border.fromBorderSide(BorderSide(color: _tinta))),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              imagemOuIlustracao(context, gravura, alt: legenda.isEmpty ? 'gravura do jornal' : legenda),
              if (legenda.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: DefaultTextStyle.merge(
                    style: FonteBloco.jornalTexto.estilo(tamanho: 12.5 * k, cor: _tinta).copyWith(fontStyle: FontStyle.italic),
                    child: TextoRico(legenda, alinhar: TextAlign.center),
                  ),
                ),
            ]),
          ),
        ColunasDeJornal(paragrafos: paragrafos, estilo: texto),
        if (classificado.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(8),
            decoration: const BoxDecoration(border: Border.fromBorderSide(BorderSide(color: _tinta, width: 2))),
            child: DefaultTextStyle.merge(
              style: FonteBloco.jornalTexto.estilo(tamanho: 14 * k, cor: _tinta, altura: 1.35),
              child: TextoRico('<b>CLASSIFICADOS.</b> $classificado'),
            ),
          ),
      ]),
    );

    return TemaBlocos.trocar(
      context,
      cores: _paleta(),
      child: PaginaSimples(
        contexto: contexto,
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        fundo: (f) => ColoredBox(color: _papel, child: f),
        child: conteudo,
      ),
    );
  }
}

/// Parágrafos em duas colunas justificadas, com fio no meio. A divisão cai
/// na linha do meio (dentro de um parágrafo, se preciso) para as duas
/// colunas terminarem juntas. Em largura curta, uma coluna só.
class ColunasDeJornal extends StatelessWidget {
  const ColunasDeJornal({super.key, required this.paragrafos, required this.estilo, this.capitular = true});
  final List<String> paragrafos;
  final TextStyle estilo;
  final bool capitular;

  static const _vao = 16.0, _minimo = 132.0;

  @override
  Widget build(BuildContext context) {
    if (paragrafos.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(builder: (context, k) {
      final duas = k.maxWidth >= _minimo * 2 + _vao;
      if (!duas) return _coluna(_todos(), primeiraComCapitular: capitular);
      final largura = (k.maxWidth - _vao) / 2;
      final (a, b, dividiu) = _dividir(largura, Directionality.of(context));
      return Stack(children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          SizedBox(width: largura, child: _coluna(a, primeiraComCapitular: capitular && !dividiu.primeiraPartida)),
          const SizedBox(width: _vao),
          SizedBox(width: largura, child: _coluna(b)),
        ]),
        Positioned(left: largura + _vao / 2 - .5, top: 0, bottom: 0, child: Container(width: 1, color: _regua)),
      ]);
    });
  }

  List<List<NoTexto>> _todos() => [for (final p in paragrafos) analisarTexto(p)];

  Widget _coluna(List<List<NoTexto>> ps, {bool primeiraComCapitular = false}) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < ps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: i == 0 && primeiraComCapitular && ps[i].isNotEmpty
                  ? Paragrafo(texto: paragrafos.first, capitular: true, fonteDaLetra: FonteBloco.jornalTitulo, corDaLetra: _tinta, escalaDaLetra: 2.4)
                  : TextoRico.nos(ps[i], alinhar: TextAlign.justify),
            ),
        ],
      );

  /// Parte no meio da altura somada. [primeiraPartida] diz se o corte caiu
  /// dentro do primeiro parágrafo (a capitular só vale inteira).
  (List<List<NoTexto>>, List<List<NoTexto>>, ({bool primeiraPartida})) _dividir(double largura, TextDirection dir) {
    final nos = _todos();
    final alturas = <double>[];
    final planos = [for (final n in nos) textoPuro(n)];
    for (final t in planos) {
      final tp = TextPainter(text: TextSpan(text: t, style: estilo), textDirection: dir, textAlign: TextAlign.justify)..layout(maxWidth: largura);
      alturas.add(tp.height);
    }
    final total = alturas.fold<double>(0, (s, h) => s + h) + 8.0 * (nos.length - 1);
    final meio = total / 2;
    var y = 0.0;
    for (var i = 0; i < nos.length; i++) {
      final fim = y + alturas[i];
      if (meio <= fim || i == nos.length - 1) {
        final tem = !planos[i].contains(r'$') && nos[i].every((n) => n is! NoFormula);
        if (tem && meio - y > estilo.fontSize! * (estilo.height ?? 1.3) && fim - meio > estilo.fontSize! * (estilo.height ?? 1.3)) {
          final tp = TextPainter(text: TextSpan(text: planos[i], style: estilo), textDirection: dir, textAlign: TextAlign.justify)..layout(maxWidth: largura);
          var corte = tp.getPositionForOffset(Offset(1, meio - y)).offset;
          while (corte > 0 && corte < planos[i].length && planos[i][corte] != ' ') {
            corte--;
          }
          if (corte > 0) {
            final (antes, depois) = dividirTexto(nos[i], corte);
            return ([...nos.take(i), antes], [_semEspacoInicial(depois), ...nos.skip(i + 1)], (primeiraPartida: i == 0));
          }
        }
        // Corte entre parágrafos: antes ou depois do que cruza o meio.
        final antes = (meio - y) < (fim - meio) ? i : i + 1;
        final c = antes.clamp(1, nos.length);
        return (nos.take(c).toList(), nos.skip(c).toList(), (primeiraPartida: false));
      }
      y = fim + 8;
    }
    return (nos, const [], (primeiraPartida: false));
  }

  List<NoTexto> _semEspacoInicial(List<NoTexto> nos) {
    if (nos.isEmpty) return nos;
    final p = nos.first;
    if (p is NoPalavras) return [NoPalavras(p.texto.trimLeft()), ...nos.skip(1)];
    return nos;
  }
}
