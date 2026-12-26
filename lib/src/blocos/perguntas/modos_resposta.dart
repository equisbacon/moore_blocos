import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Deslizante;

import '../../comum/campo_de_resposta.dart';
import '../../licao/ambiente.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/tema_blocos.dart';
import 'modo.dart';

String _fmt(double v) {
  final s = v == v.roundToDouble() ? v.toStringAsFixed(0) : v.toString();
  return s.replaceAll('.', ',');
}

/// Resposta numérica com tolerância, unidade e erros comuns.
class ModoNumero extends ModoDePergunta {
  const ModoNumero();
  @override
  String get modo => 'numero';
  @override
  String get nome => 'Resposta numérica';
  @override
  String get descricao => 'Aceita vírgula ou ponto, com tolerância e unidade. Erros comuns conhecidos ganham resposta própria.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('resposta', TipoDeCampo.numero, obrigatorio: true),
        ParametroDeBloco('tolerancia', TipoDeCampo.numero, padrao: 0),
        ParametroDeBloco('unidade', TipoDeCampo.texto),
        ParametroDeBloco('errosComuns', TipoDeCampo.lista, nota: '{valor, explica}[]; reconhece o erro e explica'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _Numero(d: d, c: c);
}

class _Numero extends StatefulWidget {
  const _Numero({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_Numero> createState() => _NumeroState();
}

class _NumeroState extends State<_Numero> {
  late final _t = TextEditingController(text: lerTexto(widget.c.salvo?['estado']) ?? '');
  Color? _cor;

  @override
  void initState() {
    super.initState();
    widget.c.verificar = _verificar;
    widget.c.revelar = () => _t.text = _fmt(lerNumero(widget.d['resposta']) ?? 0);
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
    final d = widget.d;
    final v = lerNumeroDigitado(_t.text);
    if (v == null) return const ResultadoDaPergunta.faltou('Digite um número.');
    final alvo = lerNumero(d['resposta']) ?? 0;
    final tol = lerNumero(d['tolerancia']) ?? 0;
    final ok = (v - alvo).abs() <= tol + 1e-9;
    String msg = '';
    if (!ok) {
      msg = v > alvo ? 'Passou.' : 'Faltou.';
      for (final e in lerLista(d['errosComuns'])) {
        final m = lerMapa(e);
        final val = lerNumero(m['valor']);
        if (val != null && (v - val).abs() <= tol + 1e-9) {
          msg = lerTexto(m['explica']) ?? msg;
          break;
        }
      }
    }
    final c = TemaBlocos.coresDe(context);
    setState(() => _cor = ok ? c.okBorda : c.vermelho);
    return ResultadoDaPergunta(ok: ok, msg: msg, valor: v, estado: _t.text);
  }

  @override
  Widget build(BuildContext context) {
    final un = lerTexto(widget.d['unidade']);
    final c = TemaBlocos.coresDe(context);
    return Row(children: [
      CampoDeResposta(controlador: _t, dica: 'Sua resposta', teclado: const TextInputType.numberWithOptions(decimal: true, signed: true), largura: 160, travado: widget.c.travado, cor: _cor, semente: widget.d.semente, aoMudar: () => _cor = null),
      if (un != null) Padding(padding: const EdgeInsets.only(left: 10), child: Text(un, style: TextStyle(color: c.suave))),
    ]);
  }
}

/// Resposta curta: ignora maiúsculas e acentos, aceita sinônimos.
class ModoTexto extends ModoDePergunta {
  const ModoTexto();
  @override
  String get modo => 'texto';
  @override
  String get nome => 'Resposta curta';
  @override
  String get descricao => 'Palavra ou expressão curta; ignora maiúsculas e acentos e aceita sinônimos.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('aceitas', TipoDeCampo.lista, obrigatorio: true, nota: 'texto[]'),
        ParametroDeBloco('ignorarAcentos', TipoDeCampo.bool, padrao: true),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _Texto(d: d, c: c);
}

class _Texto extends StatefulWidget {
  const _Texto({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_Texto> createState() => _TextoState();
}

class _TextoState extends State<_Texto> {
  late final _t = TextEditingController(text: lerTexto(widget.c.salvo?['estado']) ?? '');
  Color? _cor;

  @override
  void initState() {
    super.initState();
    widget.c.verificar = _verificar;
    widget.c.revelar = () {
        final a = lerLista(widget.d['aceitas']);
        if (a.isNotEmpty) _t.text = lerTexto(a.first) ?? '';
      };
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
    if (_t.text.trim().isEmpty) return const ResultadoDaPergunta.faltou('Escreva a resposta.');
    final sem = lerBool(widget.d.mapa['ignorarAcentos'], true);
    String n(String s) => sem ? normalizar(s) : s.toLowerCase().trim();
    final ok = lerLista(widget.d['aceitas']).any((a) => n(lerTexto(a) ?? '') == n(_t.text));
    final c = TemaBlocos.coresDe(context);
    setState(() => _cor = ok ? c.okBorda : c.vermelho);
    return ResultadoDaPergunta(ok: ok, msg: ok ? '' : 'Confira a grafia ou tente outra palavra.', valor: _t.text.trim(), estado: _t.text);
  }

  @override
  Widget build(BuildContext context) =>
      CampoDeResposta(controlador: _t, dica: 'Resposta', largura: 260, travado: widget.c.travado, cor: _cor, semente: widget.d.semente, aoMudar: () => _cor = null);
}

/// Estimativa no controle deslizante, com margem em porcentagem.
class ModoEstimativa extends ModoDePergunta {
  const ModoEstimativa();
  @override
  String get modo => 'estimativa';
  @override
  String get nome => 'Estimativa no controle deslizante';
  @override
  String get descricao => 'Chute dentro de uma margem. Bom para treinar senso de grandeza antes da conta.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('min', TipoDeCampo.numero, obrigatorio: true),
        ParametroDeBloco('max', TipoDeCampo.numero, obrigatorio: true),
        ParametroDeBloco('passo', TipoDeCampo.numero, padrao: 1),
        ParametroDeBloco('resposta', TipoDeCampo.numero, obrigatorio: true),
        ParametroDeBloco('toleranciaPct', TipoDeCampo.numero, padrao: 10),
        ParametroDeBloco('unidade', TipoDeCampo.texto),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _Estimativa(d: d, c: c);
}

class _Estimativa extends StatefulWidget {
  const _Estimativa({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_Estimativa> createState() => _EstimativaState();
}

class _EstimativaState extends State<_Estimativa> {
  late double _v;

  double get _min => lerNumero(widget.d['min']) ?? 0;
  double get _max => lerNumero(widget.d['max']) ?? 100;

  @override
  void initState() {
    super.initState();
    _v = lerNumero(widget.c.salvo?['estado']) ?? (_min + _max) / 2;
    widget.c.verificar = _verificar;
    widget.c.revelar = () => setState(() => _v = lerNumero(widget.d['resposta']) ?? _v);
    widget.c.addListener(_recarrega);
  }

  void _recarrega() => setState(() {});

  @override
  void dispose() {
    widget.c.removeListener(_recarrega);
    super.dispose();
  }

  ResultadoDaPergunta _verificar() {
    final d = widget.d;
    final alvo = lerNumero(d['resposta']) ?? 1;
    final tol = lerNumero(d['toleranciaPct']) ?? 10;
    final erro = (_v - alvo).abs() / alvo.abs() * 100;
    final ok = erro <= tol;
    final un = lerTexto(d['unidade']) ?? '';
    return ResultadoDaPergunta(
      ok: ok,
      msg: 'Valor real: ${_fmt(alvo)} $un. Você errou por ${erro.round()}%${ok ? ', dentro da margem.' : '.'}'.replaceAll('  ', ' '),
      valor: _v,
      estado: _v,
    );
  }

  @override
  Widget build(BuildContext context) {
    final un = lerTexto(widget.d['unidade']) ?? '';
    final travado = widget.c.travado;
    return IgnorePointer(
      ignoring: travado,
      child: Deslizante(
        min: _min,
        max: _max,
        passo: lerNumero(widget.d['passo']) ?? 1,
        valor: _v.clamp(_min, _max),
        rotulo: 'Estimativa',
        formatar: (v) => '${_fmt(v)} $un'.trim(),
        sons: AmbienteDaLicao.maybeDe(context)?.sons,
        aoMudar: (v) => setState(() => _v = v),
      ),
    );
  }
}

/// Resposta aberta: escreve, vê a resolução e se autoavalia.
class ModoAberta extends ModoDePergunta {
  const ModoAberta();
  @override
  String get modo => 'aberta';
  @override
  String get nome => 'Resposta aberta com autoavaliação';
  @override
  String get descricao => 'O aluno escreve numa caixa de largura fixa (só cresce para baixo), vê a resolução e diz como foi.';
  @override
  bool get autoavaliada => true;
  @override
  String? get rotuloDoBotao => 'Ver resolução';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('resolucao', TipoDeCampo.lista, obrigatorio: true, nota: 'bloco[]; obrigatória aqui'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _Aberta(d: d, c: c);
}

class _Aberta extends StatefulWidget {
  const _Aberta({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_Aberta> createState() => _AbertaState();
}

class _AbertaState extends State<_Aberta> {
  late final _t = TextEditingController(text: lerTexto(widget.c.salvo?['estado']) ?? '');
  bool _enviado = false;

  @override
  void initState() {
    super.initState();
    widget.c.verificar = () {
      setState(() => _enviado = true);
      return ResultadoDaPergunta(msg: 'Compare com a resolução e diga como foi.', valor: _t.text.trim(), estado: _t.text);
    };
    widget.c.addListener(() => mounted ? setState(() {}) : null);
  }

  @override
  void dispose() {
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => CampoDeResposta(
        controlador: _t,
        dica: 'Escreva com suas palavras…',
        linhas: 4,
        travado: widget.c.travado || _enviado,
        semente: widget.d.semente,
      );
}
