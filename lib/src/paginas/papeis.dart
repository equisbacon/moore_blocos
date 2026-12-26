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

// ------------------------------------------------------------------ prova

const _papelDaProva = Color(0xFFF4F1E8);
const _tintaDaProva = Color(0xFF222222);
const _caneta = Color(0xFFC0261E);

/// Folha de prova xerocada, com a correção em vermelho à mão.
class DefProva extends DefinicaoDePagina {
  const DefProva();

  @override
  String get tipo => 'prova';
  @override
  String get nome => 'Prova antiga';
  @override
  String get subtitulo => 'folha xerocada';
  @override
  String get descricao => 'Folha de prova com cabeçalho, questão, alternativas e correção em vermelho à mão.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('escola', TipoDeCampo.texto),
        ParametroDeBloco('exame', TipoDeCampo.texto),
        ParametroDeBloco('ano', TipoDeCampo.texto),
        ParametroDeBloco('aluno', TipoDeCampo.texto, padrao: 'Matheus S.'),
        ParametroDeBloco('turma', TipoDeCampo.texto, padrao: '8B'),
        ParametroDeBloco('nota', TipoDeCampo.texto, nota: 'nota circulada no canto'),
        ParametroDeBloco('questoes', TipoDeCampo.lista, obrigatorio: true, nota: '{enunciado, opcoes, svg?, nota?}[]'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => _Prova(pagina: pagina, contexto: contexto);
}

class _Prova extends StatelessWidget {
  const _Prova({required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  Widget build(BuildContext context) {
    final d = pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final fonte = FonteBloco.jornalTexto;
    final corpo = fonte.estilo(tamanho: 17.5 * k, cor: _tintaDaProva, altura: 1.35);
    final questoes = [for (final q in lerLista(d['questoes'])) lerMapa(q)];
    final nota = lerTexto(d['nota']) ?? '';
    final exame = [lerTexto(d['exame']) ?? '', lerTexto(d['ano']) ?? ''].where((e) => e.isNotEmpty).join(' · ');

    Widget sublinhado(String t) => Text(t, style: corpo.copyWith(fontSize: 15.5 * k, decoration: TextDecoration.underline));

    final folha = Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Container(
        padding: const EdgeInsets.only(bottom: 4),
        margin: const EdgeInsets.only(bottom: 8),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _tintaDaProva, width: 2))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Flexible(child: Text(lerTexto(d['escola']) ?? '', style: corpo.copyWith(fontWeight: FontWeight.w700))),
          const SizedBox(width: 10),
          Flexible(child: Text(exame, textAlign: TextAlign.right, style: corpo.copyWith(fontSize: 15 * k))),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.only(bottom: 12, right: 78),
        child: Wrap(crossAxisAlignment: WrapCrossAlignment.end, spacing: 6, runSpacing: 2, children: [
          Text('Nome:', style: corpo.copyWith(fontSize: 15.5 * k)),
          sublinhado(lerTexto(d['aluno']) ?? 'Matheus S.'),
          const SizedBox(width: 6),
          Text('Turma:', style: corpo.copyWith(fontSize: 15.5 * k)),
          sublinhado(lerTexto(d['turma']) ?? '8B'),
        ]),
      ),
      for (var i = 0; i < questoes.length; i++) _Questao(i, questoes[i], corpo, k, margemDaNota: i == 0 && nota.isNotEmpty),
    ]);

    return TemaBlocos.trocar(
      context,
      cores: CoresBlocos.claro,
      child: PaginaSimples(
        contexto: contexto,
        fundo: (f) => ColoredBox(color: _papelDaProva, child: f),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 60),
        child: Stack(clipBehavior: Clip.none, children: [
          DefaultTextStyle(style: corpo, child: folha),
          if (nota.isNotEmpty)
            Positioned(
              right: 2,
              top: 44,
              child: IgnorePointer(
                child: Transform.rotate(
                  angle: -8 * math.pi / 180,
                  child: Semantics(
                    label: 'nota $nota',
                    child: Container(
                      width: 70,
                      height: 70,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: _caneta, width: 3)),
                      child: FittedBox(fit: BoxFit.scaleDown, child: Padding(padding: const EdgeInsets.all(6), child: Text(nota, style: FonteBloco.mao.estilo(tamanho: 30, cor: _caneta, peso: FontWeight.w700)))),
                    ),
                  ),
                ),
              ),
            ),
        ]),
      ),
    );
  }
}

class _Questao extends StatelessWidget {
  const _Questao(this.i, this.q, this.corpo, this.k, {this.margemDaNota = false});

  /// A nota circulada fica por cima do canto: o enunciado desvia dela.
  final bool margemDaNota;
  final int i;
  final Map<String, Object?> q;
  final TextStyle corpo;
  final double k;

  @override
  Widget build(BuildContext context) {
    final spec = q['svg'] ?? q['img'];
    final opcoes = [for (final o in lerLista(q['opcoes'])) lerTexto(o) ?? ''];
    final nota = lerTexto(q['nota']) ?? '';
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Padding(padding: EdgeInsets.only(right: margemDaNota ? 70 : 0), child: TextoRico('<b>${i + 1})</b> ${lerTexto(q['enunciado']) ?? ''}')),
        if (spec != null) Padding(padding: const EdgeInsets.only(top: 6), child: Align(alignment: Alignment.centerLeft, child: SizedBox(width: 140, child: figuraDoCatalogo(context, spec)))),
        Padding(
          padding: const EdgeInsets.only(top: 4, left: 4),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            for (var j = 0; j < opcoes.length; j++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 1),
                child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                  SizedBox(width: 26, child: Text(letraDaAlternativa(j), style: corpo)),
                  Expanded(child: TextoRico(opcoes[j])),
                ]),
              ),
          ]),
        ),
        if (nota.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Transform.rotate(
              angle: -2 * math.pi / 180,
              alignment: Alignment.centerLeft,
              child: DefaultTextStyle.merge(style: FonteBloco.mao.estilo(tamanho: 20 * k, cor: _caneta, altura: 1.2), child: TextoRico(nota)),
            ),
          ),
      ]),
    );
  }
}

// ------------------------------------------------------------------- bula

/// Letra miúda de bula ou manual de aparelho.
class DefBula extends DefinicaoDePagina {
  const DefBula();

  @override
  String get tipo => 'bula';
  @override
  String get nome => 'Bula ou manual';
  @override
  String get subtitulo => 'letra pequena';
  @override
  String get descricao => 'Seções fixas em letra miúda, para humor e para ensinar a ler instruções.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('nome', TipoDeCampo.texto),
        ParametroDeBloco('sub', TipoDeCampo.texto),
        ParametroDeBloco('secoes', TipoDeCampo.lista, obrigatorio: true, nota: '{titulo, texto}[]'),
        ParametroDeBloco('rodape', TipoDeCampo.textoRico),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) {
    final d = pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    const tinta = Color(0xFF111111);
    final base = FonteBloco.rede.estilo(tamanho: 12.5 * k, cor: tinta, altura: 1.4);
    final secoes = [for (final s in lerLista(d['secoes'])) lerMapa(s)];
    final rodape = lerTexto(d['rodape']) ?? '';
    return TemaBlocos.trocar(
      context,
      cores: CoresBlocos.claro,
      child: PaginaSimples(
        contexto: contexto,
        fundo: (f) => ColoredBox(color: const Color(0xFFFFFFFF), child: f),
        padding: const EdgeInsets.fromLTRB(14, 16, 14, 60),
        child: DefaultTextStyle(
          style: base,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Container(
              margin: const EdgeInsets.only(bottom: 6),
              padding: const EdgeInsets.only(bottom: 4),
              decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: tinta, width: 3))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(lerTexto(d['nome']) ?? '', style: FonteBloco.rede.estilo(tamanho: 26 * k, cor: tinta, peso: FontWeight.w700, altura: 1.15)),
                Text(lerTexto(d['sub']) ?? ''),
              ]),
            ),
            for (final s in secoes) ...[
              Container(
                margin: const EdgeInsets.only(top: 10, bottom: 2),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                color: tinta,
                child: Text((lerTexto(s['titulo']) ?? '').toUpperCase(), style: base.copyWith(fontSize: 13 * k, fontWeight: FontWeight.w700, color: const Color(0xFFFFFFFF))),
              ),
              TextoRico(lerTexto(s['texto']) ?? ''),
            ],
            if (rodape.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: DefaultTextStyle.merge(style: const TextStyle(fontWeight: FontWeight.w700), child: TextoRico(rodape)),
              ),
          ]),
        ),
      ),
    );
  }
}

// --------------------------------------------------------------- cardápio

const _fundoCardapio = Color(0xFF1E1A16);
const _creme = Color(0xFFF4E9D0);
const _dourado = Color(0xFFF1C24A);

/// Cardápio de pizzaria: preços com pontilhado, combos em destaque.
class DefCardapio extends DefinicaoDePagina {
  const DefCardapio();

  @override
  String get tipo => 'cardapio';
  @override
  String get nome => 'Cardápio';
  @override
  String get subtitulo => 'preços e combos';
  @override
  String get descricao => 'Itens com preço e descrição, combos em destaque. Ótimo para porcentagem e proporção.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('casa', TipoDeCampo.texto),
        ParametroDeBloco('slogan', TipoDeCampo.texto),
        ParametroDeBloco('secoes', TipoDeCampo.lista, obrigatorio: true, nota: '{titulo, itens:{nome, desc?, preco, destaque?}[]}[]'),
        ParametroDeBloco('rodape', TipoDeCampo.textoRico, nota: 'post-it no fim'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) {
    final d = pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final base = FonteBloco.titulo.estilo(tamanho: 16 * k, cor: _creme, altura: 1.3);
    final secoes = [for (final s in lerLista(d['secoes'])) lerMapa(s)];
    final rodape = lerTexto(d['rodape']) ?? '';
    final slogan = lerTexto(d['slogan']) ?? '';
    return TemaBlocos.trocar(
      context,
      cores: CoresBlocos.escuroPadrao,
      child: PaginaSimples(
        contexto: contexto,
        fundo: (f) => ColoredBox(color: _fundoCardapio, child: f),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 60),
        child: DefaultTextStyle(
          style: base,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(border: Border.all(color: _dourado, width: 2)),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(lerTexto(d['casa']) ?? '', textAlign: TextAlign.center, style: FonteBloco.hq.estilo(tamanho: 30 * k, cor: _dourado).copyWith(letterSpacing: 1.5)),
                if (slogan.isNotEmpty) Text(slogan, textAlign: TextAlign.center, style: base.copyWith(fontSize: 14 * k)),
              ]),
            ),
            for (final s in secoes) ...[
              Padding(
                padding: const EdgeInsets.only(top: 14, bottom: 4),
                child: Text((lerTexto(s['titulo']) ?? '').toUpperCase(), style: FonteBloco.titulo.estilo(tamanho: 18 * k, cor: _dourado, peso: FontWeight.w700).copyWith(letterSpacing: 1.8)),
              ),
              for (final i in lerLista(s['itens'])) _Item(lerMapa(i), k),
            ],
            if (rodape.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: BlocoView(blocoDe('anotacao', {'estilo': 'postit', 'texto': rodape}, id: 'rodape-${sementeDe(pagina.id)}')),
              ),
          ]),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item(this.i, this.k);
  final Map<String, Object?> i;
  final double k;

  @override
  Widget build(BuildContext context) {
    final destaque = lerBool(i['destaque']);
    final desc = lerTexto(i['desc']) ?? '';
    final base = DefaultTextStyle.of(context).style;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: destaque ? BoxDecoration(color: const Color(0x24F1C24A), borderRadius: BorderRadius.circular(6)) : null,
      child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
        Flexible(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
            TextoRico(lerTexto(i['nome']) ?? ''),
            if (desc.isNotEmpty) DefaultTextStyle.merge(style: TextStyle(fontSize: 12.5 * k, color: _creme.withValues(alpha: .7)), child: TextoRico(desc)),
          ]),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            '. ' * 150,
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.clip,
            style: base.copyWith(color: _creme.withValues(alpha: .5), fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 6),
        Text(lerTexto(i['preco']) ?? '', style: base.copyWith(fontSize: 18 * k, fontWeight: FontWeight.w700)),
      ]),
    );
  }
}

// ----------------------------------------------------------------- diário

const _papelDoDiario = Color(0xFFFBF3DD);
const _tintaDoDiario = Color(0xFF3A2A18);

/// Página de diário: data, letra de mão sobre a pauta e um desenho na margem.
class DefDiario extends DefinicaoDePagina {
  const DefDiario();

  @override
  String get tipo => 'diario';
  @override
  String get nome => 'Diário';
  @override
  String get subtitulo => 'anotação datada';
  @override
  String get descricao => 'Data no topo, letra de mão, desenho na margem. Para história da ciência.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('data', TipoDeCampo.texto),
        ParametroDeBloco('titulo', TipoDeCampo.textoRico),
        ParametroDeBloco('paragrafos', TipoDeCampo.lista, obrigatorio: true, nota: 'texto rico[]'),
        ParametroDeBloco('desenho', TipoDeCampo.qualquer, nota: 'svg|img'),
        ParametroDeBloco('legenda', TipoDeCampo.textoRico, nota: 'legenda do desenho'),
        ParametroDeBloco('assinatura', TipoDeCampo.texto),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) {
    final d = pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final passo = 34.0 * k;
    final letra = FonteBloco.mao.estilo(tamanho: 20 * k, cor: _tintaDoDiario, altura: 34 / 20);
    final paragrafos = [for (final p in lerLista(d['paragrafos'])) lerTexto(p) ?? ''];
    final desenho = d['desenho'];
    final legenda = lerTexto(d['legenda']) ?? '';
    final assinatura = lerTexto(d['assinatura']) ?? '';
    const topo = 22.0;

    return TemaBlocos.trocar(
      context,
      cores: CoresBlocos.claro,
      child: PaginaSimples(
        contexto: contexto,
        padding: EdgeInsets.fromLTRB(42, topo, 20, 56),
        fundo: (f) => Stack(children: [
          Positioned.fill(child: CustomPaint(painter: _PautaDoDiario(passo, topo + passo - 7 * k))),
          f,
        ]),
        child: DefaultTextStyle(
          style: letra,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            SizedBox(
              height: passo,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(lerTexto(d['data']) ?? '', style: FonteBloco.mono.estilo(tamanho: 15 / FonteBloco.mono.escala, cor: const Color(0xFF8C6A35), peso: FontWeight.w700)),
              ),
            ),
            DefaultTextStyle.merge(
              style: FonteBloco.mao.estilo(tamanho: 30 * k, cor: _tintaDoDiario, peso: FontWeight.w700, altura: 1.7),
              child: TextoRico(lerTexto(d['titulo']) ?? ''),
            ),
            for (final p in paragrafos) Padding(padding: EdgeInsets.only(bottom: passo), child: TextoRico(p)),
            if (desenho != null)
              Align(
                alignment: Alignment.centerRight,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(0, 6, 4, passo * .4),
                  child: Transform.rotate(
                    angle: 4 * math.pi / 180,
                    child: Container(
                      width: 160,
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(color: Color(0xFFFFFFFF), boxShadow: [BoxShadow(color: Color(0x33000000), blurRadius: 8, offset: Offset(0, 3))]),
                      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        figuraDoCatalogo(context, desenho, alt: 'desenho do diário'),
                        if (legenda.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: DefaultTextStyle.merge(style: FonteBloco.mao.estilo(tamanho: 14 * k, cor: _tintaDoDiario, altura: 1.25), child: TextoRico(legenda)),
                          ),
                      ]),
                    ),
                  ),
                ),
              ),
            if (assinatura.isNotEmpty) Padding(padding: EdgeInsets.only(top: passo * .4), child: TextoRico(assinatura, alinhar: TextAlign.right)),
          ]),
        ),
      ),
    );
  }
}

/// Papel pautado com a margem avermelhada de caderno.
class _PautaDoDiario extends CustomPainter {
  _PautaDoDiario(this.passo, this.inicio);
  final double passo, inicio;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = _papelDoDiario);
    final linha = Paint()
      ..color = const Color(0xFFE0C9A0)
      ..strokeWidth = 1;
    for (var y = inicio; y < size.height; y += passo) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), linha);
    }
    canvas.drawLine(const Offset(30, 0), Offset(30, size.height), Paint()..color = const Color(0xFFC98A8A)..strokeWidth = 2);
  }

  @override
  bool shouldRepaint(_PautaDoDiario o) => o.passo != passo || o.inicio != inicio;
}
