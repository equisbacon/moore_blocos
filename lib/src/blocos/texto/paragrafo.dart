import 'package:flutter/widgets.dart';

import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/analisador.dart';
import '../../texto/texto_rico.dart';

class DefParagrafo extends DefinicaoDeBloco {
  const DefParagrafo();
  @override
  String get tipo => 'paragrafo';
  @override
  String get nome => 'Parágrafo';
  @override
  String get grupo => 'Texto e estrutura';
  @override
  String get descricao => 'O bloco básico. Aceita formatação em linha, tamanhos e capitular.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('texto', TipoDeCampo.textoRico, obrigatorio: true, nota: r'HTML restrito + $latex$ em linha'),
        ParametroDeBloco('tamanho', TipoDeCampo.opcao, padrao: 'normal', opcoes: ['normal', 'grande', 'pequeno'], nota: 'grande para frase de efeito, pequeno para nota'),
        ParametroDeBloco('capitular', TipoDeCampo.bool, padrao: false, nota: 'letra inicial grande, para abrir capítulo'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => Paragrafo(
        texto: lerTexto(b['texto']) ?? '',
        tamanho: lerTexto(b['tamanho']) ?? 'normal',
        capitular: lerBool(b['capitular']),
      );
}

class Paragrafo extends StatelessWidget {
  const Paragrafo({super.key, required this.texto, this.tamanho = 'normal', this.capitular = false, this.fonteDaLetra, this.corDaLetra, this.escalaDaLetra = 3.4});

  final String texto;
  final String tamanho;
  final bool capitular;

  /// Letra da capitular: fonte, cor e tamanho (em corpos). O livro antigo
  /// usa versalete cor de tijolo.
  final FonteBloco? fonteDaLetra;
  final Color? corDaLetra;
  final double escalaDaLetra;

  @override
  Widget build(BuildContext context) {
    final cores = TemaBlocos.coresDe(context);
    final base = DefaultTextStyle.of(context).style;
    final corpo = base.fontSize ?? 17;
    final estilo = switch (tamanho) {
      'grande' => TextStyle(fontSize: corpo * 21 / 17, height: 1.5),
      'pequeno' => TextStyle(fontSize: corpo * 15 / 17, color: cores.suave),
      _ => null,
    };
    if (!capitular) return TextoRico(texto, estilo: estilo);
    return _Capitular(nos: analisarTexto(texto), estilo: base.merge(estilo), fonte: fonteDaLetra, cor: corDaLetra, escala: escalaDaLetra);
  }
}

/// Capitular: a primeira letra ocupa duas linhas, o texto contorna e
/// depois volta para a largura toda.
class _Capitular extends StatelessWidget {
  const _Capitular({required this.nos, required this.estilo, this.fonte, this.cor, this.escala = 3.4});
  final List<NoTexto> nos;
  final TextStyle estilo;
  final FonteBloco? fonte;
  final Color? cor;
  final double escala;

  @override
  Widget build(BuildContext context) {
    final puro = textoPuro(nos);
    final inicio = puro.indexOf(RegExp(r'\S'));
    if (inicio < 0) return TextoRico.nos(nos);
    final (antes, resto) = dividirTexto(nos, inicio + 1);
    final letra = textoPuro(antes).trim();
    final cores = TemaBlocos.coresDe(context);
    final corpo = estilo.fontSize ?? 17;
    final linha = corpo * (estilo.height ?? 1.55);
    final estiloLetra = (fonte ?? FonteBloco.titulo).estilo(tamanho: corpo * escala, cor: cor ?? cores.roxoTexto, peso: fonte == null ? FontWeight.w700 : FontWeight.w400, altura: .8);
    return LayoutBuilder(builder: (context, c) {
      final tl = TextPainter(text: TextSpan(text: letra, style: estiloLetra), textDirection: TextDirection.ltr)..layout();
      final larguraLetra = tl.width + 8;
      final largura = c.maxWidth - larguraLetra;
      final textoResto = textoPuro(resto);
      final tp = TextPainter(text: TextSpan(text: textoResto, style: estilo), textDirection: TextDirection.ltr, maxLines: 2)..layout(maxWidth: largura);
      if (!tp.didExceedMaxLines) {
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 6, right: 8), child: Text(letra, style: estiloLetra)),
          Expanded(child: TextoRico.nos(resto)),
        ]);
      }
      var corte = tp.getPositionForOffset(Offset(largura, linha * 1.5)).offset;
      // Volta até o fim da palavra, para não partir no meio.
      while (corte > 0 && corte < textoResto.length && textoResto[corte] != ' ') {
        corte--;
      }
      final (lado, baixo) = dividirTexto(resto, corte);
      return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(padding: const EdgeInsets.only(top: 6, right: 8), child: Text(letra, style: estiloLetra)),
          Expanded(child: TextoRico.nos(lado)),
        ]),
        TextoRico.nos(_semEspacoInicial(baixo)),
      ]);
    });
  }

  List<NoTexto> _semEspacoInicial(List<NoTexto> nos) {
    if (nos.isEmpty) return nos;
    final p = nos.first;
    if (p is NoPalavras) return [NoPalavras(p.texto.trimLeft()), ...nos.skip(1)];
    return nos;
  }
}
