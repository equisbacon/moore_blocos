import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../comum/moldura.dart' show sementeDe;
import '../modelo/licao.dart';
import '../modelo/valores.dart';
import '../registro/bloco_view.dart';
import '../registro/definicao.dart';
import '../tema/cores_blocos.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';
import '../texto/texto_rico.dart';
import 'comum.dart';
import 'definicao.dart';

const _tinta = Color(0xFF2A2238);
const _folha = Color(0xFFFBF5E6);
const _vermelho = Color(0xFFC0392B);

/// Carta manuscrita sobre a mesa: papel pautado, selo, lacre e um bilhete.
class DefCarta extends DefinicaoDePagina {
  const DefCarta();

  @override
  String get tipo => 'carta';
  @override
  String get nome => 'Carta';
  @override
  String get subtitulo => 'papel de carta';
  @override
  String get descricao => 'Folha pautada levemente torta, letra de mão, selo no canto, lacre de cera e um bilhete colado no fim.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('local', TipoDeCampo.texto),
        ParametroDeBloco('data', TipoDeCampo.texto),
        ParametroDeBloco('selo', TipoDeCampo.texto, padrao: 'CORREIO'),
        ParametroDeBloco('lacre', TipoDeCampo.texto, nota: 'iniciais no lacre de cera'),
        ParametroDeBloco('saudacao', TipoDeCampo.textoRico),
        ParametroDeBloco('paragrafos', TipoDeCampo.lista, obrigatorio: true, nota: 'texto rico[]'),
        ParametroDeBloco('despedida', TipoDeCampo.textoRico),
        ParametroDeBloco('ps', TipoDeCampo.textoRico, nota: 'bilhete colado depois da carta'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => _Carta(pagina: pagina, contexto: contexto);
}

class _Carta extends StatelessWidget {
  const _Carta({required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  Widget build(BuildContext context) {
    final d = pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final linha = 32.0 * k;
    final letra = FonteBloco.carta.estilo(tamanho: 17 * k, cor: _tinta, altura: 32 / 17);
    final local = lerTexto(d['local']) ?? '';
    final data = lerTexto(d['data']) ?? '';
    final datado = [if (local.isNotEmpty) local, if (data.isNotEmpty) data].join(', ');
    final lacre = lerTexto(d['lacre']) ?? '';
    final ps = lerTexto(d['ps']) ?? '';

    Widget par(String? t, {TextAlign? alinhar, EdgeInsets padding = EdgeInsets.zero}) => Padding(
          padding: padding.copyWith(bottom: 12 * k),
          child: TextoRico(t ?? '', alinhar: alinhar),
        );

    final folha = Stack(clipBehavior: Clip.none, children: [
      Positioned.fill(child: CustomPaint(painter: _Pauta(linha))),
      Padding(
        padding: EdgeInsets.fromLTRB(22, 26 * k, 22, 30),
        child: DefaultTextStyle(
          style: letra,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            if (datado.isNotEmpty)
              Padding(
                padding: EdgeInsets.fromLTRB(0, 0, 70, 12 * k),
                child: Text(datado, style: letra.copyWith(fontSize: 15 * k)),
              ),
            par(lerTexto(d['saudacao'])),
            for (final p in lerLista(d['paragrafos'])) par(lerTexto(p)),
            par(lerTexto(d['despedida']), alinhar: TextAlign.right),
            if (lacre.isNotEmpty) Align(alignment: Alignment.centerRight, child: Padding(padding: const EdgeInsets.only(top: 10), child: _Lacre(lacre))),
          ]),
        ),
      ),
      Positioned(top: -14, right: 14, child: _Selo(lerTexto(d['selo']) ?? 'CORREIO')),
    ]);

    final mesa = Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Transform.rotate(
        angle: -1 * math.pi / 180,
        child: DecoratedBox(
          decoration: const BoxDecoration(color: _folha, borderRadius: BorderRadius.all(Radius.circular(3)), boxShadow: [BoxShadow(color: Color(0x59000000), blurRadius: 24, offset: Offset(0, 10))]),
          child: folha,
        ),
      ),
      if (ps.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 22, left: 6, right: 6),
          child: Transform.rotate(
            angle: 2 * math.pi / 180,
            child: BlocoView(blocoDe('anotacao', {'estilo': 'postit', 'texto': ps}, id: 'ps-${sementeDe(pagina.id)}')),
          ),
        ),
    ]);

    return TemaBlocos.trocar(
      context,
      cores: CoresBlocos.claro,
      child: PaginaSimples(
        contexto: contexto,
        padding: const EdgeInsets.fromLTRB(16, 30, 16, 40),
        fundo: (f) => DecoratedBox(
          decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF7E5D3B), Color(0xFF5A3E24)])),
          child: f,
        ),
        child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 460), child: mesa)),
      ),
    );
  }
}

/// Linhas finas azuladas do papel de carta.
class _Pauta extends CustomPainter {
  _Pauta(this.passo);
  final double passo;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0x2E6478AA)
      ..strokeWidth = 1;
    for (var y = passo; y < size.height; y += passo) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), p);
    }
  }

  @override
  bool shouldRepaint(_Pauta old) => old.passo != passo;
}

/// Selo postal: papel vermelho com a borda picotada.
class _Selo extends StatelessWidget {
  const _Selo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: 6 * math.pi / 180,
        child: Semantics(
          label: 'selo: $texto',
          child: SizedBox(
            width: 62,
            height: 74,
            child: CustomPaint(
              painter: _PintorDoSelo(),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(texto, textAlign: TextAlign.center, style: FonteBloco.titulo.estilo(tamanho: 11, cor: _folha, peso: FontWeight.w700, altura: 1.1)),
                ),
              ),
            ),
          ),
        ),
      );
}

class _PintorDoSelo extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final r = Offset.zero & size;
    canvas.drawRect(r, Paint()..color = _folha);
    canvas.drawRect(r.deflate(5), Paint()..color = _vermelho);
    canvas.drawRect(r.deflate(3), Paint()..color = _vermelho..style = PaintingStyle.stroke..strokeWidth = 1);
    // Picote: bolinhas da cor do papel cortando a borda.
    final furo = Paint()..color = const Color(0xFF7E5D3B);
    const passo = 7.0;
    for (var x = passo / 2; x < size.width; x += passo) {
      canvas.drawCircle(Offset(x, 0), 2.1, furo);
      canvas.drawCircle(Offset(x, size.height), 2.1, furo);
    }
    for (var y = passo / 2; y < size.height; y += passo) {
      canvas.drawCircle(Offset(0, y), 2.1, furo);
      canvas.drawCircle(Offset(size.width, y), 2.1, furo);
    }
  }

  @override
  bool shouldRepaint(_PintorDoSelo old) => false;
}

/// Lacre de cera com as iniciais.
class _Lacre extends StatelessWidget {
  const _Lacre(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'lacre: $texto',
        child: Container(
          width: 54,
          height: 54,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(center: Alignment(-.3, -.3), radius: .9, colors: [Color(0xFFD9534F), Color(0xFF8E1C1C)]),
            boxShadow: [BoxShadow(color: Color(0x40000000), blurRadius: 4, offset: Offset(1, 2))],
          ),
          child: Text(texto, style: FonteBloco.livroTitulo.estilo(tamanho: 18, cor: const Color(0xFFF7D7D7), altura: 1)),
        ),
      );
}
