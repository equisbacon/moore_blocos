import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/moldura.dart';
import '../../licao/ambiente.dart';
import '../../licao/estado.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/bloco_view.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';
import 'modo.dart';
import 'modos.dart';

class DefPergunta extends DefinicaoDeBloco {
  const DefPergunta();
  @override
  String get tipo => 'pergunta';
  @override
  String get nome => 'Pergunta';
  @override
  String get grupo => 'Perguntas';
  @override
  String get descricao => 'Pergunta com feedback, dicas, tentativas e resolução. O `modo` escolhe o formato da resposta.';

  @override
  List<ParametroDeBloco> get parametros => [
        ParametroDeBloco('modo', TipoDeCampo.opcao, padrao: 'unica', opcoes: nomesDosModos),
        const ParametroDeBloco('enunciado', TipoDeCampo.qualquer, obrigatorio: true, nota: 'texto rico | bloco[]: pode ter imagem, fórmula, tirinha'),
        const ParametroDeBloco('nivel', TipoDeCampo.texto, nota: 'basico | intermediario | aprofundado'),
        const ParametroDeBloco('seAcertar', TipoDeCampo.textoRico, nota: 'feedback geral'),
        const ParametroDeBloco('seErrar', TipoDeCampo.textoRico, nota: 'feedback geral'),
        const ParametroDeBloco('dicas', TipoDeCampo.lista, nota: 'texto rico[]; botão "Dica"'),
        const ParametroDeBloco('tentativas', TipoDeCampo.numero, nota: 'depois mostra a resposta; sem valor, livre'),
        const ParametroDeBloco('resolucao', TipoDeCampo.lista, nota: 'bloco[]; aparece no fim'),
        const ParametroDeBloco('pontos', TipoDeCampo.numero, padrao: 1, nota: 'peso no progresso'),
        const ParametroDeBloco('id', TipoDeCampo.texto, nota: 'nome da variável e da revisão espaçada'),
        const ParametroDeBloco('semResposta', TipoDeCampo.bool, padrao: false, nota: 'pergunta sem resposta certa'),
        const ParametroDeBloco('depois', TipoDeCampo.textoRico, nota: 'texto mostrado depois de responder (sem resposta certa)'),
        // Parâmetros dos modos, juntos (a tabela por modo está em `modosDePergunta`).
        for (final m in modosDePergunta.values)
          for (final p in m.parametros)
            ParametroDeBloco(p.nome, p.tipo, padrao: p.padrao, opcoes: p.opcoes, nota: '[${m.modo}] ${p.nota ?? ''}'.trim()),
      ];

  @override
  Iterable<Bloco> filhos(Bloco b) sync* {
    for (final campo in const ['enunciado', 'resolucao']) {
      final v = b.dados[campo];
      if (v is List) yield* b.filhos(campo);
    }
  }

  @override
  List<Problema> validar(Bloco b, String caminho) {
    final d = DadosDaPergunta(b);
    final m = modosDePergunta[d.modo];
    if (m == null) return [Problema('$caminho.modo', 'modo "${d.modo}" ainda não existe no pacote')];
    return [
      if (b.dados['enunciado'] == null) Problema('$caminho.enunciado', 'obrigatório', grave: true),
      ...m.validar(d, caminho),
    ];
  }

  @override
  Widget construir(BuildContext context, Bloco b) {
    final d = DadosDaPergunta(b);
    final modo = modosDePergunta[d.modo];
    if (modo == null) return AvisoDeBloco('Modo de pergunta "${d.modo}" ainda não existe no pacote.');
    return PerguntaView(key: ValueKey('pergunta-${b.id}'), dados: d, modo: modo);
  }
}

/// Nome de exibição do nível (`basico` vira "Básico"); texto livre passa direto.
String nomeDoNivel(String s) => switch (normalizar(s)) {
      'basico' => 'Básico',
      'intermediario' => 'Intermediário',
      'aprofundado' => 'Aprofundado',
      _ => s,
    };

/// Quadro de uma pergunta: enunciado, modo, botões, feedback e resolução.
class PerguntaView extends StatefulWidget {
  const PerguntaView({super.key, required this.dados, required this.modo});
  final DadosDaPergunta dados;
  final ModoDePergunta modo;

  @override
  State<PerguntaView> createState() => _PerguntaViewState();
}

class _PerguntaViewState extends State<PerguntaView> {
  ControleDaPergunta? _c;
  bool _feito = false;
  bool? _ok;
  int _tentativas = 0;
  int _dicas = 0;
  String? _feedback;
  bool _feedbackBom = false;
  bool _aguardaAuto = false;
  String? _auto;

  DadosDaPergunta get d => widget.dados;
  int get _max => lerInteiro(d['tentativas']) ?? 0;
  List<Object?> get _listaDicas => lerLista(d['dicas']);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c != null) return;
    final a = AmbienteDaLicao.maybeDe(context);
    final salvo = a?.estado.salvo(d.bloco.id);
    final c = ControleDaPergunta(salvo: salvo);
    c.aoResponder = (valor, {msg, estado}) => _concluir(ok: null, valor: valor, msg: msg ?? '', estado: estado);
    _c = c;
    if (salvo != null && salvo['feito'] == true) {
      _feito = true;
      c.travar();
      _ok = salvo['ok'] as bool?;
      _tentativas = lerInteiro(salvo['tentativas']) ?? 0;
      _auto = lerTexto(salvo['auto']);
      _feedback = lerTexto(salvo['msg']);
      _feedbackBom = _ok == true || (d.semResposta && _ok == null);
      _dicas = lerInteiro(salvo['dicas']) ?? 0;
    }
  }

  @override
  void dispose() {
    _c?.dispose();
    super.dispose();
  }

  void _salvar() {
    AmbienteDaLicao.maybeDe(context)?.estado.salvar(d.bloco.id, {
      'feito': _feito,
      'ok': _ok,
      'tentativas': _tentativas,
      'dicas': _dicas,
      'msg': _feedback,
      'auto': _auto,
      'valor': _ultimoValor,
      'estado': _ultimoEstado,
    });
  }

  Object? _ultimoValor, _ultimoEstado;

  void _dizer(String? msg, {required bool bom}) {
    _feedback = msg;
    _feedbackBom = bom;
  }

  String _montar(bool? ok, String msg, {bool explicacao = false}) {
    String junta(String a, String b) => [a, b].where((x) => x.isNotEmpty).join(' ');
    if (d.semResposta) return junta(lerTexto(d['depois']) ?? '', msg);
    if (ok == true) return junta(lerTexto(d['seAcertar']) ?? (explicacao && msg.isNotEmpty ? '' : 'Isso!'), msg);
    return junta(lerTexto(d['seErrar']) ?? 'Ainda não.', msg);
  }

  void _concluir({required bool? ok, Object? valor, String msg = '', Object? estado, bool explicacao = false}) {
    final a = AmbienteDaLicao.maybeDe(context);
    final texto = _montar(ok, msg, explicacao: explicacao);
    setState(() {
      _feito = true;
      _ok = ok;
      _ultimoValor = valor;
      _ultimoEstado = estado;
      _dizer(texto.isEmpty && d.semResposta ? 'Anotado.' : texto, bom: ok != false);
    });
    _c!.travar();
    _registrar(a, ok, valor);
  }

  void _registrar(AmbienteDaLicao? a, bool? ok, Object? valor) {
    if (a == null) return;
    final v = d.mapa['id'] != null ? lerTexto(d['id']) : null;
    if (v != null && valor != null) a.estado.definir(v, valor);
    _salvar();
    a.estado.emitir(EventoDaLicao(d.bloco.id, 'respondeu', correto: ok, valores: {
      'modo': d.modo,
      'tentativas': _tentativas,
      'pontos': lerNumero(d['pontos']) ?? 1,
      'valor': valor,
      'dicas': _dicas,
    }));
    if (ok == true) {
      a.sons?.tocar(Efeito.acerto);
    } else if (ok == false) {
      a.sons?.tocar(Efeito.erro);
    } else {
      a.sons?.tocar(Efeito.concluir);
    }
  }

  void _verificar() {
    final c = _c!;
    if (_feito || c.verificar == null) return;
    final r = c.verificar!();
    if (r.incompleto) {
      setState(() => _dizer(r.msg, bom: false));
      return;
    }
    final a = AmbienteDaLicao.maybeDe(context);
    if (widget.modo.autoavaliada && r.ok == null) {
      // Pergunta aberta: mostra a resolução e espera a autoavaliação.
      setState(() {
        _aguardaAuto = true;
        _dizer(r.msg, bom: true);
      });
      a?.sons?.tocar(Efeito.dica);
      return;
    }
    if (d.semResposta || r.ok == null) {
      _tentativas++;
      _concluir(ok: null, valor: r.valor, msg: r.msg, estado: r.estado);
      return;
    }
    _tentativas++;
    final fim = r.ok! || (_max > 0 && _tentativas >= _max);
    if (!fim) {
      setState(() {
        _ok = false;
        _ultimoValor = r.valor;
        _ultimoEstado = r.estado;
        _dizer(_montar(false, r.msg), bom: false);
      });
      a?.sons?.tocar(Efeito.erro);
      a?.estado.emitir(EventoDaLicao(d.bloco.id, 'errou', correto: false, valores: {'tentativas': _tentativas, 'valor': r.valor}));
      return;
    }
    if (!r.ok!) c.revelar?.call();
    _concluir(ok: r.ok, valor: r.valor, msg: r.msg, estado: r.estado, explicacao: r.explicacao);
  }

  void _autoavaliar(String como) {
    final ok = como == 'acertei' ? true : (como == 'quase' ? null : false);
    setState(() {
      _auto = como;
      _aguardaAuto = false;
      _feito = true;
      _ok = ok;
      _dizer('Anotado. Na revisão da lição esta pergunta volta se você marcou "quase" ou "errei".', bom: true);
    });
    _c!.travar();
    _registrar(AmbienteDaLicao.maybeDe(context), ok, como);
  }

  void _dica() {
    if (_dicas >= _listaDicas.length) return;
    setState(() => _dicas++);
    final a = AmbienteDaLicao.maybeDe(context);
    a?.sons?.tocar(Efeito.dica);
    a?.estado.emitir(EventoDaLicao(d.bloco.id, 'abriu-dica', valores: {'dica': _dicas}));
  }

  Widget _botao(String texto, VoidCallback? aoTocar, {bool principal = true}) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final ativo = aoTocar != null;
    return Semantics(
      button: true,
      enabled: ativo,
      child: GestureDetector(
        onTap: aoTocar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44, minWidth: 96),
          child: Moldura(
            fundo: !ativo ? c.linha : (principal ? c.roxo : c.cartao),
            borda: !ativo ? c.linha : c.roxo,
            raio: 22,
            semente: d.semente,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Center(
              widthFactor: 1,
              child: Text(texto, style: FonteBloco.titulo.estilo(tamanho: corpo * .95, cor: !ativo ? c.suave : (principal ? const Color(0xFFFFFFFF) : c.roxoTexto), peso: FontWeight.w700)),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final nivel = lerTexto(d['nivel']);
    final enunciado = d['enunciado'];
    final resolucao = d.bloco.filhos('resolucao');
    final mostraResolucao = (_feito || _aguardaAuto) && resolucao.isNotEmpty;
    final restantes = _max > 0 ? _max - _tentativas : null;
    final rotulo = widget.modo.rotuloDoBotao ?? (d.semResposta ? 'Continuar' : 'Verificar');

    return Moldura(
      fundo: c.cartao,
      borda: c.linha,
      raio: 18,
      semente: d.semente,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        if (nivel != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(color: c.roxo.withValues(alpha: .14), borderRadius: BorderRadius.circular(10)),
                child: Text(nomeDoNivel(nivel), style: FonteBloco.titulo.estilo(tamanho: corpo * .72, cor: c.roxoTexto, peso: FontWeight.w700)),
              ),
            ),
          ),
        if (enunciado is List)
          ListaDeBlocos(d.bloco.filhos('enunciado'))
        else
          TextoRico(lerTexto(enunciado) ?? '', estilo: FonteBloco.titulo.estilo(tamanho: corpo * 1.08, cor: c.tinta, peso: FontWeight.w700, altura: 1.4)),
        const SizedBox(height: 12),
        widget.modo.construir(context, d, _c!),
        if (!widget.modo.automatico) ...[
          const SizedBox(height: 14),
          Wrap(spacing: 10, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
            _botao(rotulo, _feito || _aguardaAuto ? null : _verificar),
            if (_listaDicas.isNotEmpty) _botao('Dica', _dicas >= _listaDicas.length || _feito ? null : _dica, principal: false),
            if (restantes != null && !_feito) Text(_tentativas == 0 ? '$_max tentativas' : '${restantes < 0 ? 0 : restantes} restantes', style: TextStyle(fontSize: corpo * .8, color: c.suave)),
          ]),
        ],
        if (_dicas > 0)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              for (var i = 0; i < _dicas; i++)
                Container(
                  margin: EdgeInsets.only(top: i == 0 ? 0 : 6),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: c.atencao, borderRadius: BorderRadius.circular(10)),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Dica ${i + 1}: ', style: FonteBloco.titulo.estilo(tamanho: corpo * .85, cor: c.roxoTexto, peso: FontWeight.w700)),
                    Expanded(child: TextoRico(lerTexto(_listaDicas[i]) ?? '', estilo: TextStyle(fontSize: corpo * .92))),
                  ]),
                ),
            ]),
          ),
        if (_feedback != null && _feedback!.isNotEmpty)
          Semantics(
            liveRegion: true,
            child: Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _feito && _ok == null && !d.semResposta ? c.narracao : (_feedbackBom ? c.ok : c.ruim),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _feedbackBom ? c.okBorda : c.vermelho, width: 1.6),
              ),
              child: TextoRico(_feedback!),
            ),
          ),
        if (_aguardaAuto)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              _botao('Acertei', () => _autoavaliar('acertei')),
              _botao('Quase', () => _autoavaliar('quase'), principal: false),
              _botao('Errei', () => _autoavaliar('errei'), principal: false),
            ]),
          ),
        if (mostraResolucao)
          Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('Resolução', style: FonteBloco.titulo.estilo(tamanho: corpo, cor: c.roxoTexto, peso: FontWeight.w700)),
              const SizedBox(height: 6),
              ListaDeBlocos(resolucao),
            ]),
          ),
      ]),
    );
  }
}
