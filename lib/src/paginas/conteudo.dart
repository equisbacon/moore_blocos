import 'package:flutter/widgets.dart';

import '../licao/pagina_view.dart';
import '../modelo/licao.dart';
import '../registro/definicao.dart';
import 'definicao.dart';

/// A página comum: fundo e blocos (a única que não tem campos próprios).
class DefConteudoPagina extends DefinicaoDePagina {
  const DefConteudoPagina();

  @override
  String get tipo => 'conteudo';
  @override
  String get nome => 'Conteúdo';
  @override
  String get subtitulo => 'a página comum';
  @override
  String get descricao => 'Fundo e uma coluna de blocos. Entra em cascata ao abrir ou revela um bloco por toque.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('fundo', TipoDeCampo.opcao, padrao: 'padrao', opcoes: Pagina.fundos),
        ParametroDeBloco('cor', TipoDeCampo.cor, nota: 'cor do fundo `cor`'),
        ParametroDeBloco('revelar', TipoDeCampo.opcao, padrao: 'tudo', opcoes: ['tudo', 'bloco']),
        ParametroDeBloco('traco', TipoDeCampo.opcao, opcoes: ['mao', 'limpo']),
        ParametroDeBloco('fonte', TipoDeCampo.texto),
        ParametroDeBloco('blocos', TipoDeCampo.blocos, obrigatorio: true),
      ];

  /// Os blocos da página comum moram em `Pagina.blocos`, não em `dados`.
  @override
  List<Problema> validar(Pagina p, String onde) => const [];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) =>
      PaginaDeConteudo(pagina: pagina, controlador: contexto.controlador, aoMostrarTudo: contexto.aoMostrarTudo, rolar: contexto.rolar);
}
