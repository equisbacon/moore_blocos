import 'package:flutter/widgets.dart';

import '../modelo/licao.dart';
import '../modelo/valores.dart';
import '../registro/definicao.dart';
import '../tema/cores_blocos.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';
import '../texto/texto_rico.dart';
import 'comum.dart';
import 'definicao.dart';

const _papel = Color(0xFFFDFCF4);
const _tinta = Color(0xFF1F2E4A);
const _titulo = Color(0xFFC0392B);

/// Folha de caderno pautado com margem, furos e anotações à mão.
class DefCaderno extends DefinicaoDePagina {
  const DefCaderno();

  @override
  String get tipo => 'caderno';
  @override
  String get nome => 'Caderno';
  @override
  String get subtitulo => 'folha pautada';
  @override
  String get descricao => 'Folha de caderno com furos, margem e pauta. Cada linha é uma anotação em letra de mão; marcas (círculo, risco, sublinhado) saem do texto rico.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('titulo', TipoDeCampo.textoRico),
        ParametroDeBloco('linhas', TipoDeCampo.lista, obrigatorio: true, nota: 'texto rico[]; marcas: <span data-rough="circle|strike|under" data-cor="#C0392B">'),
        ParametroDeBloco('marcas', TipoDeCampo.opcao, opcoes: ['circulo', 'risco', 'sublinhado'], nota: 'documentação: as marcas vão no texto, com data-rough'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => _Caderno(pagina: pagina, contexto: contexto);
}

class _Caderno extends StatelessWidget {
  const _Caderno({required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  Widget build(BuildContext context) {
    final d = pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final passo = 32.0 * k;
    final escala = FonteBloco.caneta.escala;
    final linha = FonteBloco.caneta.estilo(tamanho: 24 * k / escala, cor: _tinta, altura: 32 / 24);
    final titulo = lerTexto(d['titulo']) ?? '';

    final texto = DefaultTextStyle(
      style: linha,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        if (titulo.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(bottom: passo),
            child: DefaultTextStyle.merge(
              style: FonteBloco.caneta.estilo(tamanho: 34 * k / escala, cor: _titulo, peso: FontWeight.w700, altura: 32 / 34),
              child: TextoRico(titulo),
            ),
          ),
        for (final l in lerLista(d['linhas']))
          Padding(padding: EdgeInsets.only(bottom: passo), child: TextoRico(lerTexto(l) ?? '')),
        Padding(
          padding: const EdgeInsets.only(top: 0),
          child: Center(
            child: Transform.rotate(angle: -4 * 3.14159265 / 180, child: figuraDaPose(context, 'mooSent', largura: 150)),
          ),
        ),
      ]),
    );

    return TemaBlocos.trocar(
      context,
      cores: CoresBlocos.claro,
      child: PaginaSimples(
        contexto: contexto,
        padding: EdgeInsets.fromLTRB(56, 38 * k, 18, 40),
        fundo: (f) => Stack(children: [
          Positioned.fill(child: CustomPaint(painter: _PintorDoCaderno(passo, 70 * k))),
          f,
        ]),
        child: texto,
      ),
    );
  }
}

/// Fundo: papel, pauta azul, margem vermelha e os furos do fichário.
class _PintorDoCaderno extends CustomPainter {
  _PintorDoCaderno(this.passo, this.inicio);
  final double passo, inicio;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _papel);
    final pauta = Paint()
      ..color = const Color(0xFF9CC3E8)
      ..strokeWidth = 1;
    for (var y = inicio; y < size.height; y += passo) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), pauta);
    }
    // Margem do caderno.
    canvas.drawLine(const Offset(44, 0), Offset(44, size.height), Paint()..color = const Color(0xFFF08A8A)..strokeWidth = 2);
    final furo = Paint()..color = const Color(0xD92A2A2A);
    for (var i = 0; i < 4; i++) {
      final y = 48.0 + i * 136;
      if (y < size.height) canvas.drawCircle(Offset(20, y), 8, furo);
    }
  }

  @override
  bool shouldRepaint(_PintorDoCaderno old) => old.passo != passo || old.inicio != inicio;
}
