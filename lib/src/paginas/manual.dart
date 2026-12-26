import 'package:flutter/widgets.dart';

import '../comum/moldura.dart' show LinhaTracejada, sementeDe;
import '../licao/ambiente.dart';
import '../licao/estado.dart';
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

const _papel = Color(0xFFFFF9E0);
const _tinta = Color(0xFF222222);
const _amarelo = Color(0xFFFFD400);

/// Manual de montagem de kit: faixa preta, quadro de peças e passos
/// numerados com desenho, aviso de atenção e "feito".
class DefManual extends DefinicaoDePagina {
  const DefManual();

  @override
  String get tipo => 'manual';
  @override
  String get nome => 'Manual de montagem';
  @override
  String get subtitulo => 'estilo kit de robótica';
  @override
  String get descricao => 'Cabeçalho de manual, quadro de peças e passos numerados com desenho, aviso de atenção e "feito".';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('marca', TipoDeCampo.texto, padrao: 'MANUAL'),
        ParametroDeBloco('codigo', TipoDeCampo.texto),
        ParametroDeBloco('titulo', TipoDeCampo.textoRico),
        ParametroDeBloco('pecas', TipoDeCampo.lista, nota: '{nome, qtd, svg|img}[]'),
        ParametroDeBloco('passos', TipoDeCampo.lista, obrigatorio: true, nota: '{texto, svg?, img?, atencao?}[]'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => _Manual(pagina: pagina, contexto: contexto);
}

class _Manual extends StatefulWidget {
  const _Manual({required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  State<_Manual> createState() => _ManualState();
}

class _ManualState extends State<_Manual> {
  final _feitos = <int>{};

  void _alternar(int i) {
    setState(() => _feitos.contains(i) ? _feitos.remove(i) : _feitos.add(i));
    AmbienteDaLicao.maybeDe(context)?.estado.emitir(EventoDaLicao(widget.pagina.id, 'marcou', valores: {'passo': i, 'feitos': _feitos.length}));
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final marca = lerTexto(d['marca']) ?? 'MANUAL';
    final codigo = lerTexto(d['codigo']) ?? '';
    final titulo = lerTexto(d['titulo']) ?? '';
    final pecas = [for (final p in lerLista(d['pecas'])) lerMapa(p)];
    final passos = [for (final p in lerLista(d['passos'])) lerMapa(p)];
    final mono = FonteBloco.mono.estilo(tamanho: 14 / FonteBloco.mono.escala, cor: _amarelo, peso: FontWeight.w700);

    final faixa = Container(
      color: _tinta,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Flexible(child: Text(marca, style: mono.copyWith(letterSpacing: 1.4), maxLines: 1, overflow: TextOverflow.ellipsis)),
        const SizedBox(width: 12),
        if (codigo.isNotEmpty) Text(codigo, style: mono.copyWith(letterSpacing: 1.4), maxLines: 1),
      ]),
    );

    final quadroDePecas = pecas.isEmpty
        ? null
        : Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
            child: DecoratedBox(
              decoration: BoxDecoration(color: const Color(0xFFFFFFFF), border: Border.all(color: _tinta, width: 3), borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text('Peças', style: FonteBloco.titulo.estilo(tamanho: 16 * k, cor: _tinta, peso: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Wrap(spacing: 10, runSpacing: 8, children: [for (final p in pecas) _Peca(p, k)]),
                ]),
              ),
            ),
          );

    return TemaBlocos.trocar(
      context,
      cores: CoresBlocos.claro,
      child: PaginaSimples(
        contexto: widget.contexto,
        fundo: (f) => ColoredBox(color: _papel, child: f),
        padding: const EdgeInsets.only(bottom: 60),
        child: DefaultTextStyle(
          style: FonteBloco.titulo.estilo(tamanho: 16 * k, cor: _tinta),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            faixa,
            if (titulo.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
                child: DefaultTextStyle.merge(
                  style: FonteBloco.titulo.estilo(tamanho: 28 * k, cor: _tinta, peso: FontWeight.w700, altura: 1.05),
                  child: TextoRico(titulo),
                ),
              )
            else
              const SizedBox(height: 14),
            ?quadroDePecas,
            for (var i = 0; i < passos.length; i++) _Passo(i, passos[i], k, feito: _feitos.contains(i), aoMarcar: () => _alternar(i), id: widget.pagina.id),
          ]),
        ),
      ),
    );
  }
}

class _Peca extends StatelessWidget {
  const _Peca(this.dados, this.k);
  final Map<String, Object?> dados;
  final double k;

  @override
  Widget build(BuildContext context) {
    final spec = dados['svg'] ?? dados['img'];
    final nome = lerTexto(dados['nome']) ?? '';
    final qtd = lerTexto(dados['qtd']) ?? '';
    return SizedBox(
      width: 88,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        SizedBox(width: 64, height: 64, child: spec == null ? const SizedBox() : figuraDoCatalogo(context, spec, alt: nome)),
        if (qtd.isNotEmpty) Text('${qtd}x', style: FonteBloco.titulo.estilo(tamanho: 12 * k, cor: _tinta, peso: FontWeight.w700)),
        Text(nome, textAlign: TextAlign.center, style: FonteBloco.titulo.estilo(tamanho: 12 * k, cor: _tinta, altura: 1.15)),
      ]),
    );
  }
}

class _Passo extends StatelessWidget {
  const _Passo(this.i, this.dados, this.k, {required this.feito, required this.aoMarcar, required this.id});
  final int i;
  final Map<String, Object?> dados;
  final double k;
  final bool feito;
  final VoidCallback aoMarcar;
  final String id;

  @override
  Widget build(BuildContext context) {
    final spec = dados['svg'] ?? dados['img'];
    final atencao = lerTexto(dados['atencao']) ?? '';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      const Padding(padding: EdgeInsets.symmetric(horizontal: 16), child: LinhaTracejada(cor: Color(0xFFBBBBBB), espessura: 2, traco: 6, vao: 4)),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: const BoxDecoration(color: _tinta, shape: BoxShape.circle),
            child: FittedBox(fit: BoxFit.scaleDown, child: Text('${i + 1}', style: FonteBloco.titulo.estilo(tamanho: 22, cor: _amarelo, peso: FontWeight.w700))),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              Padding(padding: const EdgeInsets.only(top: 6, bottom: 6), child: TextoRico(lerTexto(dados['texto']) ?? '')),
              if (spec != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    width: 140,
                    padding: const EdgeInsets.all(4),
                    margin: const EdgeInsets.only(bottom: 6),
                    decoration: BoxDecoration(color: const Color(0xFFFFFFFF), border: Border.all(color: _tinta, width: 2), borderRadius: BorderRadius.circular(8)),
                    child: figuraDoCatalogo(context, spec, alt: 'desenho do passo ${i + 1}'),
                  ),
                ),
              if (atencao.isNotEmpty)
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(color: _amarelo, border: Border.all(color: _tinta, width: 2.5), borderRadius: BorderRadius.circular(8)),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Padding(padding: EdgeInsets.only(top: 1), child: SinalDeAtencao()),
                    const SizedBox(width: 8),
                    Expanded(child: DefaultTextStyle.merge(style: TextStyle(fontSize: 14 * k, fontWeight: FontWeight.w700), child: TextoRico(atencao))),
                  ]),
                ),
              Semantics(
                checked: feito,
                button: true,
                label: 'Feito',
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: aoMarcar,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 40),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      widthFactor: 1,
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        CaixaDeMarcar(marcada: feito, cor: _tinta, tamanho: 20),
                        const SizedBox(width: 6),
                        Text('Feito', style: FonteBloco.titulo.estilo(tamanho: 14 * k, cor: _tinta, peso: FontWeight.w700)),
                      ]),
                    ),
                  ),
                ),
              ),
            ]),
          ),
        ]),
      ),
    ]);
  }
}

// ---------------------------------------------------------------- receita

const _papelReceita = Color(0xFFFFFDF6);
const _tintaReceita = Color(0xFF3A2A1A);
const _tomate = Color(0xFFC0392B);

/// Receita: tempo e rendimento, ingredientes que o aluno marca e passos.
class DefReceita extends DefinicaoDePagina {
  const DefReceita();

  @override
  String get tipo => 'receita';
  @override
  String get nome => 'Receita';
  @override
  String get subtitulo => 'ingredientes e preparo';
  @override
  String get descricao => 'Tempo, rendimento, ingredientes que o aluno marca e passos numerados. Bom para frações, química e proporção.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('titulo', TipoDeCampo.textoRico),
        ParametroDeBloco('tempo', TipoDeCampo.texto),
        ParametroDeBloco('rende', TipoDeCampo.texto),
        ParametroDeBloco('dificuldade', TipoDeCampo.texto, padrao: 'fácil'),
        ParametroDeBloco('ingredientes', TipoDeCampo.lista, obrigatorio: true, nota: '{qtd, nome}[]'),
        ParametroDeBloco('passos', TipoDeCampo.lista, obrigatorio: true, nota: 'texto rico[]'),
        ParametroDeBloco('nota', TipoDeCampo.textoRico, nota: 'post-it final'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => _Receita(pagina: pagina, contexto: contexto);
}

class _Receita extends StatefulWidget {
  const _Receita({required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  State<_Receita> createState() => _ReceitaState();
}

class _ReceitaState extends State<_Receita> {
  final _marcados = <int>{};

  void _alternar(int i, int total) {
    setState(() => _marcados.contains(i) ? _marcados.remove(i) : _marcados.add(i));
    final a = AmbienteDaLicao.maybeDe(context);
    a?.estado.emitir(EventoDaLicao(widget.pagina.id, _marcados.length == total ? 'completou' : 'marcou', valores: {'item': i, 'marcados': _marcados.length}));
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final tempo = lerTexto(d['tempo']) ?? '';
    final rende = lerTexto(d['rende']) ?? '';
    final dificuldade = lerTexto(d['dificuldade']) ?? 'fácil';
    final ingredientes = [for (final i in lerLista(d['ingredientes'])) lerMapa(i)];
    final passos = [for (final p in lerLista(d['passos'])) lerTexto(p) ?? ''];
    final nota = lerTexto(d['nota']) ?? '';
    final corpo = FonteBloco.titulo.estilo(tamanho: 16 * k, cor: _tintaReceita, altura: 1.4);

    Widget chip(String t, {Widget? icone}) => DecoratedBox(
          decoration: BoxDecoration(color: const Color(0xFFFFE9C2), borderRadius: BorderRadius.circular(999)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 3),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icone != null) ...[icone, const SizedBox(width: 5)],
              Flexible(child: Text(t, style: FonteBloco.titulo.estilo(tamanho: 13 * k, cor: _tintaReceita, peso: FontWeight.w700))),
            ]),
          ),
        );

    return TemaBlocos.trocar(
      context,
      cores: CoresBlocos.claro,
      child: PaginaSimples(
        contexto: widget.contexto,
        fundo: (f) => ColoredBox(color: _papelReceita, child: f),
        padding: const EdgeInsets.fromLTRB(18, 20, 18, 60),
        child: DefaultTextStyle(
          style: corpo,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            DefaultTextStyle.merge(
              style: FonteBloco.jornalTitulo.estilo(tamanho: 28 * k, cor: _tintaReceita, peso: FontWeight.w700, altura: 1.1),
              child: TextoRico(lerTexto(d['titulo']) ?? ''),
            ),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 6, children: [
              if (tempo.isNotEmpty) chip(tempo, icone: const RelogioDesenhado(cor: _tintaReceita)),
              if (rende.isNotEmpty) chip(rende),
              chip(dificuldade),
            ]),
            const SizedBox(height: 14),
            DecoratedBox(
              decoration: BoxDecoration(color: const Color(0xFFF6EAD0), borderRadius: BorderRadius.circular(14)),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                  Text('Ingredientes', style: corpo.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  for (var i = 0; i < ingredientes.length; i++) _Ingrediente(ingredientes[i], marcado: _marcados.contains(i), aoTocar: () => _alternar(i, ingredientes.length), estilo: corpo),
                ]),
              ),
            ),
            Padding(padding: const EdgeInsets.only(top: 16, bottom: 8), child: Text('Modo de preparo', style: corpo.copyWith(fontWeight: FontWeight.w700))),
            for (var i = 0; i < passos.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                  SizedBox(width: 26, child: Text('${i + 1}.', style: corpo.copyWith(fontWeight: FontWeight.w700, color: _tomate))),
                  Expanded(child: TextoRico(passos[i])),
                ]),
              ),
            if (nota.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: BlocoView(blocoDe('anotacao', {'estilo': 'postit', 'texto': nota}, id: 'nota-${sementeDe(widget.pagina.id)}')),
              ),
          ]),
        ),
      ),
    );
  }
}

class _Ingrediente extends StatelessWidget {
  const _Ingrediente(this.dados, {required this.marcado, required this.aoTocar, required this.estilo});
  final Map<String, Object?> dados;
  final bool marcado;
  final VoidCallback aoTocar;
  final TextStyle estilo;

  @override
  Widget build(BuildContext context) {
    final qtd = lerTexto(dados['qtd']) ?? '';
    final nome = lerTexto(dados['nome']) ?? '';
    return Semantics(
      checked: marcado,
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: aoTocar,
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Row(children: [
              CaixaDeMarcar(marcada: marcado, cor: _tomate, tamanho: 20),
              const SizedBox(width: 10),
              Expanded(
                child: AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 160),
                  style: marcado ? estilo.copyWith(decoration: TextDecoration.lineThrough, color: estilo.color?.withValues(alpha: .55)) : estilo,
                  child: TextoRico(qtd.isEmpty ? nome : '<b>$qtd</b> $nome'),
                ),
              ),
            ]),
          ),
          const LinhaTracejada(cor: Color(0xFFC9A96B), traco: 1.5, vao: 3),
        ]),
      ),
    );
  }
}
