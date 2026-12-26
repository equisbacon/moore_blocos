import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/balao.dart';
import '../../comum/campo_de_resposta.dart';
import '../../licao/ambiente.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/analisador.dart';
import '../../texto/expressao.dart';
import '../../texto/formula_bloco.dart';
import 'modo.dart';

/// Parte de um texto com lacunas: texto solto ou lacuna.
class _Parte {
  const _Parte.texto(this.texto)
      : lacuna = null,
        indice = -1;
  const _Parte.lacuna(this.lacuna, this.indice) : texto = null;
  final String? texto;
  final String? lacuna;
  final int indice;
}

List<_Parte> _partir(String fonte, RegExp padrao) {
  final r = <_Parte>[];
  var i = 0, n = 0;
  for (final m in padrao.allMatches(fonte)) {
    if (m.start > i) r.add(_Parte.texto(fonte.substring(i, m.start)));
    r.add(_Parte.lacuna(m[1], n++));
    i = m.end;
  }
  if (i < fonte.length) r.add(_Parte.texto(fonte.substring(i)));
  return r;
}

String _plano(String s) => textoPuro(analisarTexto(s));

/// Monta a frase com widgets no lugar das lacunas.
Widget _frase(BuildContext context, List<_Parte> partes, Widget Function(_Parte) lacuna) {
  final base = DefaultTextStyle.of(context).style;
  return Text.rich(
    TextSpan(
      style: base.copyWith(height: 2.1),
      children: [
        for (final p in partes)
          if (p.lacuna == null) TextSpan(text: _plano(p.texto!)) else WidgetSpan(alignment: PlaceholderAlignment.middle, child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: lacuna(p))),
      ],
    ),
  );
}

// ---------------------------------------------------------------- lacuna

class ModoLacuna extends ModoDePergunta {
  const ModoLacuna();
  @override
  String get modo => 'lacuna';
  @override
  String get nome => 'Completar lacuna (digitando)';
  @override
  String get descricao => 'Texto com lacunas [[resposta|alternativa]].';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('texto', TipoDeCampo.texto, obrigatorio: true, nota: 'texto com [[…]]; várias respostas aceitas separadas por |'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _Lacuna(d: d, c: c);
}

class _Lacuna extends StatefulWidget {
  const _Lacuna({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_Lacuna> createState() => _LacunaState();
}

class _LacunaState extends State<_Lacuna> {
  late final List<_Parte> _partes = _partir(lerTexto(widget.d['texto']) ?? '', RegExp(r'\[\[([^\]]+)\]\]'));
  late final List<TextEditingController> _t;
  late List<Color?> _cores;

  int get _n => _partes.where((p) => p.lacuna != null).length;

  @override
  void initState() {
    super.initState();
    final salvo = lerLista(widget.c.salvo?['estado']);
    _t = [for (var i = 0; i < _n; i++) TextEditingController(text: i < salvo.length ? lerTexto(salvo[i]) ?? '' : '')];
    _cores = List.filled(_n, null);
    widget.c.verificar = _verificar;
    widget.c.revelar = () {
      var k = 0;
      for (final p in _partes) {
        if (p.lacuna != null) _t[k++].text = p.lacuna!.split('|').first;
      }
    };
    widget.c.addListener(_recarrega);
  }

  void _recarrega() => setState(() {});

  @override
  void dispose() {
    widget.c.removeListener(_recarrega);
    for (final t in _t) {
      t.dispose();
    }
    super.dispose();
  }

  ResultadoDaPergunta _verificar() {
    if (_t.any((t) => t.text.trim().isEmpty)) return const ResultadoDaPergunta.faltou('Preencha todas as lacunas.');
    final c = TemaBlocos.coresDe(context);
    var certas = 0, k = 0;
    final cores = <Color?>[];
    for (final p in _partes) {
      if (p.lacuna == null) continue;
      final ok = p.lacuna!.split('|').any((a) => normalizar(a) == normalizar(_t[k].text));
      if (ok) certas++;
      cores.add(ok ? c.okBorda : c.vermelho);
      k++;
    }
    setState(() => _cores = cores);
    return ResultadoDaPergunta(ok: certas == _n, msg: '$certas de $_n lacunas certas.', valor: _t.map((t) => t.text.trim()).join(', '), estado: [for (final t in _t) t.text]);
  }

  @override
  Widget build(BuildContext context) => _frase(
        context,
        _partes,
        (p) => CampoDeResposta(
          controlador: _t[p.indice],
          compacto: true,
          largura: (p.lacuna!.split('|').first.length * 11.0 + 36).clamp(72, 220),
          travado: widget.c.travado,
          cor: _cores[p.indice],
          rotulo: 'lacuna ${p.indice + 1}',
          aoMudar: () => _cores[p.indice] = null,
        ),
      );
}

// ----------------------------------------------------------- lacunaOpcoes

class ModoLacunaOpcoes extends ModoDePergunta {
  const ModoLacunaOpcoes();
  @override
  String get modo => 'lacunaOpcoes';
  @override
  String get nome => 'Completar lacuna (escolhendo)';
  @override
  String get descricao => 'Lista suspensa desenhada no estilo do app (não usa o menu do sistema).';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('texto', TipoDeCampo.texto, obrigatorio: true, nota: 'texto com {{a|b*|c}}; * marca a certa'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _LacunaOpcoes(d: d, c: c);
}

class _LacunaOpcoes extends StatefulWidget {
  const _LacunaOpcoes({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_LacunaOpcoes> createState() => _LacunaOpcoesState();
}

class _LacunaOpcoesState extends State<_LacunaOpcoes> {
  late final List<_Parte> _partes = _partir(lerTexto(widget.d['texto']) ?? '', RegExp(r'\{\{([^}]+)\}\}'));
  late List<int?> _sel;
  List<bool?>? _resultado;

  List<String> _opcoes(_Parte p) => [for (final o in p.lacuna!.split('|')) o.endsWith('*') ? o.substring(0, o.length - 1) : o];
  int _certa(_Parte p) => p.lacuna!.split('|').indexWhere((o) => o.endsWith('*'));
  int get _n => _partes.where((p) => p.lacuna != null).length;

  @override
  void initState() {
    super.initState();
    final salvo = lerLista(widget.c.salvo?['estado']);
    _sel = [for (var i = 0; i < _n; i++) i < salvo.length ? lerInteiro(salvo[i]) : null];
    widget.c.verificar = _verificar;
    widget.c.revelar = () => setState(() {
          var k = 0;
          for (final p in _partes) {
            if (p.lacuna != null) _sel[k++] = _certa(p);
          }
        });
    widget.c.addListener(_recarrega);
  }

  void _recarrega() => setState(() {});

  @override
  void dispose() {
    widget.c.removeListener(_recarrega);
    super.dispose();
  }

  ResultadoDaPergunta _verificar() {
    if (_sel.any((s) => s == null)) return const ResultadoDaPergunta.faltou('Escolha uma opção em cada lacuna.');
    var k = 0, certas = 0;
    final res = <bool?>[];
    for (final p in _partes) {
      if (p.lacuna == null) continue;
      final ok = _sel[k] == _certa(p);
      if (ok) certas++;
      res.add(ok);
      k++;
    }
    setState(() => _resultado = res);
    return ResultadoDaPergunta(ok: certas == _n, msg: '$certas de $_n certas.', valor: '$certas de $_n', estado: _sel);
  }

  void _abrir(BuildContext contexto, _Parte p) {
    if (widget.c.travado) return;
    final caixa = contexto.findRenderObject() as RenderBox;
    final pos = caixa.localToGlobal(Offset(caixa.size.width / 2, caixa.size.height));
    final c = TemaBlocos.coresDe(contexto);
    final opcoes = _opcoes(p);
    AmbienteDaLicao.tocar(contexto, Efeito.alternar);
    mostrarBalao(
      contexto,
      pos,
      construir: (fechar) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var i = 0; i < opcoes.length; i++)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              setState(() {
                _sel[p.indice] = i;
                _resultado = null;
              });
              fechar();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
              child: Text(opcoes[i], style: FonteBloco.titulo.estilo(tamanho: 15, cor: c.tinta, peso: FontWeight.w700)),
            ),
          ),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    return _frase(context, _partes, (p) {
      final s = _sel[p.indice];
      final res = _resultado?[p.indice];
      return Builder(
        builder: (ctx) => Semantics(
          button: true,
          label: 'lacuna ${p.indice + 1}',
          child: GestureDetector(
            onTap: () => _abrir(ctx, p),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: res == null ? c.roxo.withValues(alpha: s == null ? .08 : .16) : (res ? c.ok : c.ruim),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: res == null ? c.roxo : (res ? c.okBorda : c.vermelho), width: 1.8),
              ),
              child: Text('${s == null ? '…' : _opcoes(p)[s]} ▾', style: FonteBloco.titulo.estilo(tamanho: 15, cor: c.roxoTexto, peso: FontWeight.w700)),
            ),
          ),
        ),
      );
    });
  }
}

// --------------------------------------------------------------- arrastar

class ModoArrastar extends ModoDePergunta {
  const ModoArrastar();
  @override
  String get modo => 'arrastar';
  @override
  String get nome => 'Arrastar palavras para lacunas';
  @override
  String get descricao => 'Arraste as palavras do banco para as lacunas (ou toque na palavra e na lacuna).';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('texto', TipoDeCampo.texto, obrigatorio: true, nota: 'texto com [[n]]'),
        ParametroDeBloco('banco', TipoDeCampo.lista, obrigatorio: true, nota: 'texto[]; inclui distratores'),
        ParametroDeBloco('certas', TipoDeCampo.lista, obrigatorio: true, nota: 'texto[]; palavra certa de cada lacuna'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _Arrastar(d: d, c: c);
}

class _Arrastar extends StatefulWidget {
  const _Arrastar({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_Arrastar> createState() => _ArrastarState();
}

class _ArrastarState extends State<_Arrastar> {
  late final List<_Parte> _partes = _partir(lerTexto(widget.d['texto']) ?? '', RegExp(r'\[\[(\d+)\]\]'));
  late final List<String> _banco = [for (final b in lerLista(widget.d['banco'])) lerTexto(b) ?? ''];
  late final List<int> _ordem = embaralhar([for (var i = 0; i < _banco.length; i++) i], widget.d.semente);
  late final Map<int, int> _nas = {}; // lacuna -> palavra do banco
  List<bool?>? _res;

  List<String> get _certas => [for (final b in lerLista(widget.d['certas'])) lerTexto(b) ?? ''];
  int get _n => _partes.where((p) => p.lacuna != null).length;

  @override
  void initState() {
    super.initState();
    final salvo = lerMapa(widget.c.salvo?['estado']);
    for (final e in salvo.entries) {
      final k = int.tryParse(e.key), v = lerInteiro(e.value);
      if (k != null && v != null) _nas[k] = v;
    }
    widget.c.verificar = _verificar;
    widget.c.revelar = () => setState(() {
          for (var i = 0; i < _certas.length; i++) {
            final j = _banco.indexOf(_certas[i]);
            if (j >= 0) _nas[i] = j;
          }
        });
    widget.c.addListener(_recarrega);
  }

  void _recarrega() => setState(() {});

  @override
  void dispose() {
    widget.c.removeListener(_recarrega);
    super.dispose();
  }

  int? _lacunaVazia() {
    for (var i = 0; i < _n; i++) {
      if (!_nas.containsKey(i)) return i;
    }
    return null;
  }

  void _por(int palavra, [int? lacuna]) {
    if (widget.c.travado) return;
    final alvo = lacuna ?? _lacunaVazia();
    if (alvo == null) return;
    AmbienteDaLicao.tocar(context, Efeito.encaixar);
    setState(() {
      _nas.removeWhere((_, v) => v == palavra);
      _nas[alvo] = palavra;
      _res = null;
    });
  }

  ResultadoDaPergunta _verificar() {
    if (_nas.length < _n) return const ResultadoDaPergunta.faltou('Preencha todas as lacunas.');
    final res = [for (var i = 0; i < _n; i++) _banco[_nas[i]!] == _certas[i]];
    final certas = res.where((x) => x).length;
    setState(() => _res = res);
    return ResultadoDaPergunta(ok: certas == _n, msg: '$certas de $_n no lugar certo.', valor: [for (var i = 0; i < _n; i++) _banco[_nas[i]!]].join(', '), estado: {for (final e in _nas.entries) '${e.key}': e.value});
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    Widget palavra(String t, {Color? fundo, Color? borda}) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(color: fundo ?? c.roxo.withValues(alpha: .14), borderRadius: BorderRadius.circular(12), border: Border.all(color: borda ?? c.roxo, width: 1.6)),
          child: Text(t, style: FonteBloco.titulo.estilo(tamanho: corpo * .92, cor: c.roxoTexto, peso: FontWeight.w700)),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      _frase(context, _partes, (p) {
        final i = int.tryParse(p.lacuna ?? '') ?? p.indice;
        final cheia = _nas[i];
        final r = _res?[i];
        return DragTarget<int>(
          onAcceptWithDetails: (d) => _por(d.data, i),
          builder: (context, candidatos, _) => GestureDetector(
            onTap: cheia == null || widget.c.travado ? null : () => setState(() => _nas.remove(i)),
            child: cheia == null
                ? Container(
                    width: 84,
                    height: 34,
                    decoration: BoxDecoration(
                      color: candidatos.isEmpty ? null : c.roxo.withValues(alpha: .15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: candidatos.isEmpty ? c.suave : c.roxo, width: 1.6),
                    ),
                  )
                : palavra(_banco[cheia], fundo: r == null ? null : (r ? c.ok : c.ruim), borda: r == null ? null : (r ? c.okBorda : c.vermelho)),
          ),
        );
      }),
      const SizedBox(height: 12),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final j in _ordem)
          if (!_nas.containsValue(j))
            Draggable<int>(
              data: j,
              maxSimultaneousDrags: widget.c.travado ? 0 : 1,
              feedback: Opacity(opacity: .92, child: DefaultTextStyle(style: DefaultTextStyle.of(context).style, child: DecoratedBox(decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), boxShadow: const [BoxShadow(color: Color(0x40000000), blurRadius: 10, offset: Offset(0, 4))]), child: palavra(_banco[j])))),
              childWhenDragging: Opacity(opacity: .3, child: palavra(_banco[j])),
              child: GestureDetector(onTap: () => _por(j), child: palavra(_banco[j])),
            ),
      ]),
      const SizedBox(height: 6),
      Text('Arraste a palavra até a lacuna, ou toque nela (vai para a próxima lacuna vazia).', style: TextStyle(fontSize: corpo * .8, color: c.suave)),
    ]);
  }
}

// --------------------------------------------------------------- expressao

class ModoExpressao extends ModoDePergunta {
  const ModoExpressao();
  @override
  String get modo => 'expressao';
  @override
  String get nome => 'Expressão matemática';
  @override
  String get descricao => 'O aluno digita uma fórmula. A correção testa valores, então aceita formas equivalentes (2x+2 = 2(x+1)).';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('resposta', TipoDeCampo.texto, obrigatorio: true, nota: 'expressão em função das variáveis'),
        ParametroDeBloco('respostaTex', TipoDeCampo.latex, nota: 'para mostrar a solução'),
        ParametroDeBloco('variaveis', TipoDeCampo.lista, nota: 'texto[]; padrão ["x"]'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _ExpressaoCampo(d: d, c: c);
}

class _ExpressaoCampo extends StatefulWidget {
  const _ExpressaoCampo({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_ExpressaoCampo> createState() => _ExpressaoCampoState();
}

class _ExpressaoCampoState extends State<_ExpressaoCampo> {
  late final _t = TextEditingController(text: lerTexto(widget.c.salvo?['estado']) ?? '');
  Color? _cor;
  bool _mostraSolucao = false;

  Set<String> get _vars {
    final v = {for (final x in lerLista(widget.d['variaveis'])) ?lerTexto(x)};
    return v.isEmpty ? {'x'} : v;
  }

  @override
  void initState() {
    super.initState();
    widget.c.verificar = _verificar;
    widget.c.revelar = () => setState(() => _mostraSolucao = true);
    widget.c.addListener(_recarrega);
  }

  void _recarrega() => setState(() {});

  @override
  void dispose() {
    widget.c.removeListener(_recarrega);
    _t.dispose();
    super.dispose();
  }

  ResultadoDaPergunta _verificar() {
    if (_t.text.trim().isEmpty) return const ResultadoDaPergunta.faltou('Escreva a expressão.');
    final vars = _vars;
    final f = Expressao.ler(_t.text, variaveis: vars);
    if (f == null) return ResultadoDaPergunta.faltou('Não consegui ler essa expressão. Use ${vars.join(', ')}, números, + − * / ^ e parênteses.');
    final g = Expressao.ler(lerTexto(widget.d['resposta']) ?? '', variaveis: vars);
    final ok = g != null && Expressao.equivalentes(f, g, vars);
    final c = TemaBlocos.coresDe(context);
    setState(() => _cor = ok ? c.okBorda : c.vermelho);
    return ResultadoDaPergunta(ok: ok, msg: ok ? 'Equivalente à resposta esperada, mesmo escrita de outro jeito.' : 'Testei com alguns valores e não bateu.', valor: _t.text.trim(), estado: _t.text);
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final tex = lerTexto(widget.d['respostaTex']);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('Use ${_vars.join(', ')}, + − * / ^ e parênteses. Ex.: 2x^2 + 3', style: TextStyle(fontSize: (DefaultTextStyle.of(context).style.fontSize ?? 17) * .8, color: c.suave)),
      const SizedBox(height: 8),
      CampoDeResposta(controlador: _t, dica: 'Sua expressão', largura: 280, travado: widget.c.travado, cor: _cor, semente: widget.d.semente, aoMudar: () => _cor = null),
      if (_mostraSolucao && tex != null)
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Row(children: [Text('Uma resposta: ', style: TextStyle(color: c.suave)), FormulaTex(tex, tamanho: 20)]),
        ),
    ]);
  }
}
