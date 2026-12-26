import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../blocos/redes/pessoas.dart';
import '../comum/moldura.dart';
import '../licao/ambiente.dart';
import '../licao/estado.dart';
import '../modelo/bloco.dart';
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

// --------------------------------------------------------------- verbete

const _linhaWiki = Color(0xFFA2A9B1);
const _fundoWiki = Color(0xFFF8F9FA);
const _tintaWiki = Color(0xFF202122);
const _linkWiki = Color(0xFF0645AD);

/// Página de enciclopédia inventada: caixa de informações, sumário, seções
/// e referências.
class DefVerbete extends DefinicaoDePagina {
  const DefVerbete();

  @override
  String get tipo => 'verbete';
  @override
  String get nome => 'Verbete de enciclopédia';
  @override
  String get subtitulo => 'página de wiki inventada';
  @override
  String get descricao => 'Título, caixa de informações à direita, sumário, seções e referências.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('enciclopedia', TipoDeCampo.texto, padrao: 'Moorepédia'),
        ParametroDeBloco('titulo', TipoDeCampo.textoRico),
        ParametroDeBloco('caixa', TipoDeCampo.lista, nota: '[rótulo, valor][]'),
        ParametroDeBloco('intro', TipoDeCampo.textoRico),
        ParametroDeBloco('secoes', TipoDeCampo.lista, nota: '{titulo, texto}[]'),
        ParametroDeBloco('refs', TipoDeCampo.lista, nota: 'texto rico[]'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => _Verbete(pagina: pagina, contexto: contexto);
}

class _Verbete extends StatelessWidget {
  const _Verbete({required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  Widget build(BuildContext context) {
    final d = pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final corpo = FonteBloco.rede.estilo(tamanho: 15 * k, cor: _tintaWiki, altura: 1.5);
    final serifa = FonteBloco.jornalTexto;
    final caixa = [for (final c in lerLista(d['caixa'])) lerLista(c)];
    final secoes = [for (final s in lerLista(d['secoes'])) lerMapa(s)];
    final refs = [for (final r in lerLista(d['refs'])) lerTexto(r) ?? ''];
    final titulo = lerTexto(d['titulo']) ?? '';

    Widget h(String t, double tamanho) => Container(
          margin: const EdgeInsets.only(top: 16, bottom: 6),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _linhaWiki))),
          child: Text(t, style: serifa.estilo(tamanho: tamanho * k * 1.12, cor: _tintaWiki, altura: 1.25)),
        );

    final infobox = DecoratedBox(
      decoration: BoxDecoration(color: _fundoWiki, border: Border.all(color: _linhaWiki)),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          color: const Color(0xFFEAECF0),
          padding: const EdgeInsets.all(4),
          child: DefaultTextStyle.merge(style: TextStyle(fontSize: 13 * k, fontWeight: FontWeight.w700), child: TextoRico(titulo, alinhar: TextAlign.center)),
        ),
        for (final c in caixa)
          if (c.length >= 2)
            Container(
              decoration: const BoxDecoration(border: Border(top: BorderSide(color: Color(0xFFEAECF0)))),
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 4, child: Text(lerTexto(c[0]) ?? '', style: corpo.copyWith(fontSize: 13 * k, fontWeight: FontWeight.w700, height: 1.35))),
                Expanded(flex: 6, child: DefaultTextStyle.merge(style: TextStyle(fontSize: 13 * k, height: 1.35), child: TextoRico(lerTexto(c[1]) ?? ''))),
              ]),
            ),
      ]),
    );

    final sumario = secoes.isEmpty
        ? null
        : Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(color: _fundoWiki, border: Border.all(color: _linhaWiki)),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                  Text('Conteúdo', style: corpo.copyWith(fontSize: 13 * k, fontWeight: FontWeight.w700)),
                  for (var i = 0; i < secoes.length; i++) Text('${i + 1} ${lerTexto(secoes[i]['titulo']) ?? ''}', style: corpo.copyWith(fontSize: 13 * k, color: _linkWiki)),
                ]),
              ),
            ),
          );

    final intro = DefaultTextStyle.merge(style: TextStyle(fontSize: 15 * k), child: TextoRico(lerTexto(d['intro']) ?? ''));

    final abertura = LayoutBuilder(
      builder: (context, c) {
        final estreito = c.maxWidth < 330;
        final esquerda = Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          intro,
          if (sumario != null) Padding(padding: const EdgeInsets.only(top: 10), child: sumario),
        ]);
        if (estreito) {
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            if (caixa.isNotEmpty) Padding(padding: const EdgeInsets.only(bottom: 10), child: infobox),
            esquerda,
          ]);
        }
        return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: esquerda),
          if (caixa.isNotEmpty) ...[const SizedBox(width: 12), SizedBox(width: c.maxWidth * .46, child: infobox)],
        ]);
      },
    );

    return TemaBlocos.trocar(
      context,
      cores: CoresBlocos.claro,
      child: PaginaSimples(
        contexto: contexto,
        fundo: (f) => ColoredBox(color: const Color(0xFFFFFFFF), child: f),
        padding: const EdgeInsets.only(bottom: 60),
        child: DefaultTextStyle(
          style: corpo,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(color: _fundoWiki, border: Border(bottom: BorderSide(color: _linhaWiki))),
              child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Flexible(child: Text(lerTexto(d['enciclopedia']) ?? 'Moorepédia', style: FonteBloco.jornalTitulo.estilo(tamanho: 18 * k, cor: _tintaWiki, peso: FontWeight.w700), maxLines: 1, overflow: TextOverflow.ellipsis)),
                const SizedBox(width: 10),
                const Lupa(cor: _tintaWiki, tamanho: 18),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                Container(
                  margin: const EdgeInsets.only(top: 14, bottom: 2),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _linhaWiki))),
                  child: DefaultTextStyle.merge(
                    style: serifa.estilo(tamanho: 32 * k, cor: _tintaWiki, altura: 1.2),
                    child: TextoRico(titulo),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2, bottom: 10),
                  child: Text('Da enciclopédia livre (e inventada)', style: corpo.copyWith(fontSize: 13 * k, color: const Color(0xFF54595D))),
                ),
                abertura,
                for (final s in secoes) ...[
                  h(lerTexto(s['titulo']) ?? '', 22),
                  TextoRico(lerTexto(s['texto']) ?? ''),
                ],
                if (refs.isNotEmpty) ...[
                  h('Referências', 22),
                  for (var i = 0; i < refs.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 3),
                      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        SizedBox(width: 24, child: Text('${i + 1}.', style: corpo.copyWith(fontSize: 13 * k, color: _linkWiki))),
                        Expanded(child: DefaultTextStyle.merge(style: TextStyle(fontSize: 13 * k), child: TextoRico(refs[i]))),
                      ]),
                    ),
                ],
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

// ----------------------------------------------------------------- e-mail

/// Caixa de entrada: lista de e-mails em cima e a mensagem aberta embaixo.
class DefEmail extends DefinicaoDePagina {
  const DefEmail();

  @override
  String get tipo => 'email';
  @override
  String get nome => 'E-mail';
  @override
  String get subtitulo => 'caixa de entrada';
  @override
  String get descricao => 'Lista de e-mails de um lado e o e-mail aberto embaixo. Pode ter blocos dentro da mensagem.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('emails', TipoDeCampo.lista, obrigatorio: true, nota: '{de, assunto, previa, hora, para?, texto[], blocos?, anexo?, novo?}[]'),
      ];

  @override
  Iterable<Bloco> blocos(Pagina p) sync* {
    for (final e in lerLista(p.dados['emails'])) {
      yield* blocosDe(lerMapa(e)['blocos']);
    }
  }

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => _Email(pagina: pagina, contexto: contexto);
}

class _Email extends StatefulWidget {
  const _Email({required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  State<_Email> createState() => _EmailState();
}

class _EmailState extends State<_Email> {
  int _aberto = 0;
  final _lidos = <int>{};

  List<Map<String, Object?>> get _emails => [for (final e in lerLista(widget.pagina.dados['emails'])) lerMapa(e)];

  @override
  void initState() {
    super.initState();
    _lidos.add(0);
  }

  void _abrir(int i) {
    if (i == _aberto) return;
    setState(() {
      _aberto = i;
      _lidos.add(i);
    });
    final a = AmbienteDaLicao.maybeDe(context);
    a?.sons?.tocar(Efeito.pegar);
    a?.estado.emitir(EventoDaLicao(widget.pagina.id, 'abriu', valores: {'indice': i}));
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final emails = _emails;
    final fundo = c.escuro ? const Color(0xFF1C1C1E) : const Color(0xFFFFFFFF);
    final corpo = FonteBloco.rede.estilo(tamanho: 15 * k, cor: c.tinta, altura: 1.45);
    final atual = emails.isEmpty ? null : emails[_aberto.clamp(0, emails.length - 1)];

    final lista = Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < emails.length; i++)
        _LinhaDeEmail(
          emails[i],
          k: k,
          aberto: i == _aberto,
          naoLido: lerBool(emails[i]['novo']) && !_lidos.contains(i),
          aoTocar: () => _abrir(i),
        ),
    ]);

    return PaginaSimples(
      contexto: widget.contexto,
      fundo: (f) => ColoredBox(color: fundo, child: f),
      padding: const EdgeInsets.only(bottom: 60),
      child: DefaultTextStyle(
        style: corpo,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          lista,
          if (atual != null) _Mensagem(key: ValueKey(_aberto), dados: atual, k: k, id: '${widget.pagina.id}-m$_aberto'),
        ]),
      ),
    );
  }
}

class _LinhaDeEmail extends StatelessWidget {
  const _LinhaDeEmail(this.m, {required this.k, required this.aberto, required this.naoLido, required this.aoTocar});
  final Map<String, Object?> m;
  final double k;
  final bool aberto, naoLido;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final de = pessoaDe(lerTexto(m['de']));
    final peso = naoLido ? FontWeight.w700 : FontWeight.w400;
    TextStyle t(double tam, {Color? cor, FontWeight? p}) => FonteBloco.rede.estilo(tamanho: tam * k, cor: cor ?? c.tinta, peso: p ?? peso, altura: 1.3);
    return Semantics(
      button: true,
      selected: aberto,
      label: '${de.nome}: ${lerTexto(m['assunto']) ?? ''}',
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: aoTocar,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(color: aberto ? c.narracao : null, border: Border(bottom: BorderSide(color: c.linha))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            AvatarDePessoa(lerTexto(m['de']), tamanho: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(de.nome, maxLines: 1, overflow: TextOverflow.ellipsis, style: t(15)),
                Text(lerTexto(m['assunto']) ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: t(14)),
                Text(lerTexto(m['previa']) ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: t(12, cor: c.suave, p: FontWeight.w400)),
              ]),
            ),
            const SizedBox(width: 8),
            Text(lerTexto(m['hora']) ?? '', style: t(12, cor: c.suave, p: FontWeight.w400)),
          ]),
        ),
      ),
    );
  }
}

class _Mensagem extends StatelessWidget {
  const _Mensagem({super.key, required this.dados, required this.k, required this.id});
  final Map<String, Object?> dados;
  final double k;
  final String id;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final de = pessoaDe(lerTexto(dados['de']));
    final textos = [for (final t in lerLista(dados['texto'])) lerTexto(t) ?? ''];
    final blocos = blocosDe(dados['blocos']);
    final anexo = lerTexto(dados['anexo']) ?? '';
    final pequeno = FonteBloco.rede.estilo(tamanho: 13 * k, cor: c.suave, altura: 1.3);
    return Padding(
      padding: const EdgeInsets.all(14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Text(lerTexto(dados['assunto']) ?? '', style: FonteBloco.rede.estilo(tamanho: 20 * k, cor: c.tinta, peso: FontWeight.w700, altura: 1.25)),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(children: [
            AvatarDePessoa(lerTexto(dados['de']), tamanho: 36),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                Text(de.nome, style: FonteBloco.rede.estilo(tamanho: 15 * k, cor: c.tinta, peso: FontWeight.w700)),
                Text('para ${lerTexto(dados['para']) ?? 'você'} · ${lerTexto(dados['hora']) ?? ''}', style: pequeno),
              ]),
            ),
          ]),
        ),
        for (final t in textos) Padding(padding: const EdgeInsets.only(bottom: 10), child: TextoRico(t)),
        if (blocos.isNotEmpty) ListaDeBlocos(blocos),
        if (anexo.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            widthFactor: 1,
            child: Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(border: Border.all(color: c.linha), borderRadius: BorderRadius.circular(8)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                SizedBox(width: 16, height: 16, child: CustomPaint(painter: _IconeDeAnexo(c.suave))),
                const SizedBox(width: 6),
                Flexible(child: Text(anexo, style: pequeno.copyWith(color: c.tinta))),
              ]),
            ),
          ),
      ]),
    );
  }
}

class _IconeDeAnexo extends CustomPainter {
  _IconeDeAnexo(this.cor);
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeJoin = StrokeJoin.round;
    canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromLTWH(1, 2, size.width - 2, size.height - 4), const Radius.circular(2)), p);
    canvas.drawPath(
      Path()
        ..moveTo(2, size.height - 4)
        ..lineTo(size.width * .38, size.height * .5)
        ..lineTo(size.width * .6, size.height * .72)
        ..lineTo(size.width * .75, size.height * .58)
        ..lineTo(size.width - 2, size.height - 4),
      p,
    );
    canvas.drawCircle(Offset(size.width * .3, size.height * .3), 1.4, Paint()..color = cor);
  }

  @override
  bool shouldRepaint(_IconeDeAnexo o) => o.cor != cor;
}

// ------------------------------------------------------------------ busca

/// Resultados de busca falsos: o aluno diz "confio" ou "desconfio" e vê o
/// porquê.
class DefBusca extends DefinicaoDePagina {
  const DefBusca();

  @override
  String get tipo => 'busca';
  @override
  String get nome => 'Página de busca';
  @override
  String get subtitulo => 'checar fontes';
  @override
  String get descricao => 'Resultados de busca falsos. O aluno marca "confio" ou "desconfio" e vê o motivo.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('consulta', TipoDeCampo.texto),
        ParametroDeBloco('total', TipoDeCampo.texto, padrao: '1.230.000'),
        ParametroDeBloco('resultados', TipoDeCampo.lista, obrigatorio: true, nota: '{site, titulo, trecho, confiavel, porque}[]'),
      ];

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => _Busca(pagina: pagina, contexto: contexto);
}

class _Busca extends StatefulWidget {
  const _Busca({required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  State<_Busca> createState() => _BuscaState();
}

class _BuscaState extends State<_Busca> {
  /// Voto do aluno por resultado: true = confio.
  final _votos = <int, bool>{};

  void _votar(int i, bool confio, bool confiavel) {
    if (_votos.containsKey(i)) return;
    setState(() => _votos[i] = confio);
    final ok = confio == confiavel;
    final a = AmbienteDaLicao.maybeDe(context);
    a?.sons?.tocar(ok ? Efeito.acerto : Efeito.erro);
    a?.estado.emitir(EventoDaLicao(widget.pagina.id, 'julgou', correto: ok, valores: {'resultado': i, 'confio': confio}));
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final d = widget.pagina.dados;
    final k = TemaBlocos.tamanhoDe(context) / 17;
    final resultados = [for (final r in lerLista(d['resultados'])) lerMapa(r)];
    final fundo = c.escuro ? const Color(0xFF202124) : const Color(0xFFFFFFFF);
    final azul = c.escuro ? const Color(0xFF8AB4F8) : const Color(0xFF1A0DAB);
    final base = FonteBloco.rede.estilo(tamanho: 14 * k, cor: c.tinta, altura: 1.4);

    return PaginaSimples(
      contexto: widget.contexto,
      fundo: (f) => ColoredBox(color: fundo, child: f),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 60),
      child: DefaultTextStyle(
        style: base,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: fundo,
              border: Border.all(color: c.linha),
              borderRadius: BorderRadius.circular(999),
              boxShadow: const [BoxShadow(color: Color(0x1F000000), blurRadius: 4, offset: Offset(0, 1))],
            ),
            child: Row(children: [
              Lupa(cor: c.suave),
              const SizedBox(width: 8),
              Expanded(child: Text(lerTexto(d['consulta']) ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: base.copyWith(fontSize: 16 * k))),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text('Aproximadamente ${lerTexto(d['total']) ?? '1.230.000'} resultados', style: base.copyWith(fontSize: 13 * k, color: c.suave)),
          ),
          for (var i = 0; i < resultados.length; i++)
            _Resultado(
              resultados[i],
              k: k,
              azul: azul,
              voto: _votos[i],
              aoVotar: (confio) => _votar(i, confio, lerBool(resultados[i]['confiavel'])),
            ),
        ]),
      ),
    );
  }
}

class _Resultado extends StatelessWidget {
  const _Resultado(this.r, {required this.k, required this.azul, required this.voto, required this.aoVotar});
  final Map<String, Object?> r;
  final double k;
  final Color azul;
  final bool? voto;
  final void Function(bool confio) aoVotar;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final confiavel = lerBool(r['confiavel']);
    final respondeu = voto != null;
    final ok = respondeu && voto == confiavel;
    final borda = !respondeu ? const Color(0x00000000) : (ok ? c.okBorda : c.vermelho);
    final fundo = !respondeu ? null : (ok ? c.ok : c.ruim);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(color: fundo, border: Border.all(color: borda), borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Text(lerTexto(r['site']) ?? '', style: FonteBloco.rede.estilo(tamanho: 12 * k, cor: c.suave)),
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 2),
            child: Text(lerTexto(r['titulo']) ?? '', style: FonteBloco.rede.estilo(tamanho: 19 * k, cor: azul, peso: FontWeight.w500, altura: 1.25)),
          ),
          TextoRico(lerTexto(r['trecho']) ?? ''),
          const SizedBox(height: 8),
          Wrap(spacing: 6, runSpacing: 6, children: [
            _Voto('Confio', escolhido: voto == true, apagado: respondeu && voto != true, aoTocar: respondeu ? null : () => aoVotar(true)),
            _Voto('Desconfio', escolhido: voto == false, apagado: respondeu && voto != false, aoTocar: respondeu ? null : () => aoVotar(false)),
          ]),
          if (respondeu)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: TextoRico('<b>${ok ? 'Isso.' : 'Não.'}</b> ${lerTexto(r['porque']) ?? ''}'),
            ),
        ]),
      ),
    );
  }
}

class _Voto extends StatelessWidget {
  const _Voto(this.texto, {required this.escolhido, required this.apagado, required this.aoTocar});
  final String texto;
  final bool escolhido, apagado;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final k = TemaBlocos.tamanhoDe(context) / 17;
    return Semantics(
      button: true,
      enabled: aoTocar != null,
      selected: escolhido,
      label: texto,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: aoTocar,
        child: Opacity(
          opacity: apagado ? .45 : 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 36),
            child: Moldura(
              fundo: escolhido ? c.roxo : c.cartao,
              borda: c.roxo,
              raio: 10,
              rascunho: false,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
              child: Center(
                widthFactor: 1,
                child: Text(texto, style: FonteBloco.titulo.estilo(tamanho: 13 * k, cor: escolhido ? const Color(0xFFFFFFFF) : c.roxoTexto, peso: FontWeight.w700)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
