import 'package:flutter/widgets.dart';

import '../../comum/moldura.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../texto/texto_rico.dart';

const _papel = Color(0xFFF3EEDF), _tinta = Color(0xFF1D1A14), _borda = Color(0xFFCFC6AE), _regua = Color(0xFFB9AE92);

class DefManchete extends DefinicaoDeBloco {
  const DefManchete();
  @override
  String get tipo => 'manchete';
  @override
  String get nome => 'Recorte de jornal';
  @override
  String get grupo => 'Gêneros falsos';
  @override
  String get descricao => 'Notícia em formato de jornal antigo, dentro de uma página comum. Para a página inteira, use o tipo "Jornal".';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('jornal', TipoDeCampo.texto, nota: 'nome do jornal (letra gótica)'),
        ParametroDeBloco('data', TipoDeCampo.texto),
        ParametroDeBloco('preco', TipoDeCampo.texto),
        ParametroDeBloco('titulo', TipoDeCampo.textoRico),
        ParametroDeBloco('texto', TipoDeCampo.textoRico, nota: 'em duas colunas quando cabe'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => RecorteDeJornal(
        jornal: lerTexto(b['jornal']) ?? '',
        data: lerTexto(b['data']) ?? '',
        preco: lerTexto(b['preco']) ?? '',
        titulo: lerTexto(b['titulo']) ?? '',
        texto: lerTexto(b['texto']) ?? '',
        semente: sementeDe(b.id),
      );
}

class RecorteDeJornal extends StatelessWidget {
  const RecorteDeJornal({super.key, this.jornal = '', this.data = '', this.preco = '', this.titulo = '', this.texto = '', this.semente = 1});
  final String jornal, data, preco, titulo, texto;
  final int semente;

  @override
  Widget build(BuildContext context) {
    final estiloTexto = FonteBloco.jornalTexto.estilo(tamanho: 15, cor: _tinta);
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: Semantics(
          container: true,
          label: 'Recorte de jornal: $titulo',
          child: Moldura(
            fundo: _papel,
            borda: _borda,
            larguraBorda: 1.2,
            raio: 3,
            semente: semente,
            padding: const EdgeInsets.all(16),
            child: DefaultTextStyle(
              style: estiloTexto,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                if (jornal.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(jornal, textAlign: TextAlign.center, style: FonteBloco.jornalNome.estilo(tamanho: 30, cor: _tinta, altura: 1.15)),
                  ),
                const _FiletDuplo(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 2, 0, 2),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Flexible(child: Text(data.toUpperCase(), style: estiloTexto.copyWith(fontSize: 12, letterSpacing: .6, height: 1.3))),
                    const SizedBox(width: 8),
                    Text(preco.toUpperCase(), style: estiloTexto.copyWith(fontSize: 12, letterSpacing: .6, height: 1.3)),
                  ]),
                ),
                Container(height: 1, color: _tinta),
                const SizedBox(height: 8),
                if (titulo.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: DefaultTextStyle.merge(
                      style: FonteBloco.jornalTitulo.estilo(tamanho: 26, cor: _tinta, peso: FontWeight.w700, altura: 1.08),
                      child: TextoRico(titulo),
                    ),
                  ),
                if (texto.isNotEmpty) _Colunas(texto: texto, estilo: estiloTexto.copyWith(fontSize: 15, height: 1.4)),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Dois fios finos juntos sob o nome do jornal (a borda "dupla" do impresso).
class _FiletDuplo extends StatelessWidget {
  const _FiletDuplo();
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 4,
        child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [Container(height: 1.2, color: _tinta), Container(height: 1.2, color: _tinta)]),
      );
}

/// Texto em duas colunas justificadas, com fio entre elas, quando a largura
/// pede (colunas de pelo menos 160). Com marcação no texto, uma coluna só.
class _Colunas extends StatelessWidget {
  const _Colunas({required this.texto, required this.estilo});
  final String texto;
  final TextStyle estilo;

  static const _vao = 18.0;

  @override
  Widget build(BuildContext context) {
    final simples = !texto.contains('<') && !texto.contains(r'$');
    return LayoutBuilder(builder: (context, k) {
      final duas = simples && k.maxWidth >= 160 * 2 + _vao;
      if (!duas) return TextoRico(texto, estilo: estilo, alinhar: simples ? TextAlign.justify : null);
      final largura = (k.maxWidth - _vao) / 2;
      final (a, b) = _dividir(texto, estilo, largura, Directionality.of(context));
      Widget coluna(String t) => Text(t, textAlign: TextAlign.justify, style: estilo);
      return IntrinsicHeight(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SizedBox(width: largura, child: coluna(a)),
          SizedBox(width: _vao, child: Center(child: Container(width: 1, color: _regua))),
          SizedBox(width: largura, child: coluna(b)),
        ]),
      );
    });
  }

  /// Parte o texto na linha do meio, para as duas colunas terminarem juntas.
  (String, String) _dividir(String t, TextStyle estilo, double largura, TextDirection dir) {
    final tp = TextPainter(text: TextSpan(text: t, style: estilo), textDirection: dir, textAlign: TextAlign.justify)..layout(maxWidth: largura);
    final linhas = tp.computeLineMetrics();
    if (linhas.length < 2) return (t, '');
    final k = (linhas.length / 2).ceil();
    final m = linhas[k];
    final idx = tp.getPositionForOffset(Offset(1, m.baseline - m.ascent + m.height / 2)).offset;
    if (idx <= 0 || idx >= t.length) return (t, '');
    return (t.substring(0, idx).trimRight(), t.substring(idx).trimLeft());
  }
}
