import 'package:flutter/widgets.dart';

import '../licao/pagina_view.dart';
import '../modelo/bloco.dart';
import '../modelo/licao.dart';
import '../modelo/valores.dart';
import '../registro/bloco_view.dart';
import '../registro/definicao.dart';
import '../licao/ambiente.dart';

/// O que o app entrega a cada página: o controlador do botão avançar, o
/// aviso de que o aluno já viu tudo e se a página deve rolar sozinha.
class ContextoDaPagina {
  const ContextoDaPagina({this.controlador, this.aoMostrarTudo, this.rolar = true});

  final ControladorDePagina? controlador;

  /// Chamado quando a página chegou ao fim (libera o avançar).
  final VoidCallback? aoMostrarTudo;

  /// Põe a página num [SingleChildScrollView]. Páginas de tela cheia
  /// (stories, curtos, chat) ignoram: elas mesmas cuidam da rolagem.
  final bool rolar;
}

/// Um tipo de página (jornal, carta, stories...): como no catálogo, é
/// "o jeito de mostrar" uma lista de blocos ou de dados próprios.
abstract class DefinicaoDePagina {
  const DefinicaoDePagina();

  String get tipo;
  String get nome;
  String get subtitulo => '';
  String get descricao => '';
  List<ParametroDeBloco> get parametros;

  /// Blocos que moram nos campos próprios (folhas do livro, blocos do
  /// blog, e-mails), para validar e percorrer.
  Iterable<Bloco> blocos(Pagina p) => const [];

  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto);

  /// Confere os campos próprios: só o que é obrigatório.
  List<Problema> validar(Pagina p, String onde) => [
        for (final par in parametros)
          if (par.obrigatorio && p.dados[par.nome] == null) Problema('$onde.${par.nome}', 'obrigatório', grave: true),
      ];
}

/// Monta a página pelo `tipo`. Tipo desconhecido vira aviso, sem quebrar.
class PaginaView extends StatelessWidget {
  const PaginaView({super.key, required this.pagina, this.controlador, this.aoMostrarTudo, this.rolar = true});

  final Pagina pagina;
  final ControladorDePagina? controlador;
  final VoidCallback? aoMostrarTudo;
  final bool rolar;

  @override
  Widget build(BuildContext context) {
    final d = AmbienteDaLicao.maybeDe(context)?.registro.pagina(pagina.tipo);
    if (d == null) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          AvisoDeBloco('Tipo de página "${pagina.tipo}" ainda não existe no pacote.'),
          if (pagina.blocos.isNotEmpty) ListaDeBlocos(pagina.blocos),
        ]),
      );
    }
    return d.construir(context, pagina, ContextoDaPagina(controlador: controlador, aoMostrarTudo: aoMostrarTudo, rolar: rolar));
  }
}

/// Casca das páginas sem passos: rola (se pedido), enche a altura e avisa
/// que está tudo à mostra assim que aparece.
class PaginaSimples extends StatefulWidget {
  const PaginaSimples({super.key, required this.contexto, required this.child, this.fundo, this.padding = EdgeInsets.zero});

  final ContextoDaPagina contexto;
  final Widget child;

  /// Pintado atrás de tudo, em toda a altura.
  final Widget Function(Widget filho)? fundo;
  final EdgeInsets padding;

  @override
  State<PaginaSimples> createState() => _PaginaSimplesState();
}

class _PaginaSimplesState extends State<PaginaSimples> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.contexto.aoMostrarTudo?.call();
    });
  }

  @override
  Widget build(BuildContext context) {
    Widget corpo = Padding(padding: widget.padding, child: widget.child);
    if (widget.fundo != null) corpo = widget.fundo!(corpo);
    if (!widget.contexto.rolar) return corpo;
    return LayoutBuilder(
      builder: (context, c) => SingleChildScrollView(
        child: ConstrainedBox(constraints: BoxConstraints(minHeight: c.maxHeight.isFinite ? c.maxHeight : 0), child: corpo),
      ),
    );
  }
}

/// Os blocos de uma página como coluna (campo `blocos` dentro de um tipo).
List<Bloco> blocosDe(Object? v) => [
      for (final x in lerLista(v))
        if (x is Map) Bloco.deJson(x),
    ];
