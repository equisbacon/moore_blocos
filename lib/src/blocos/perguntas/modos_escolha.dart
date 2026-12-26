import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/arquivos.dart';
import '../../comum/moldura.dart';
import '../../comum/personagens.dart';
import '../midia/imagem.dart' show ImagemReservada;
import '../../licao/ambiente.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';
import 'modo.dart';

List<Object?> _opcoes(DadosDaPergunta d) => lerLista(d['opcoes']);

/// Escolha única: uma alternativa, com explicação por alternativa.
class ModoUnica extends ModoDePergunta {
  const ModoUnica();
  @override
  String get modo => 'unica';
  @override
  String get nome => 'Escolha única';
  @override
  String get descricao => 'A clássica. Cada alternativa pode ter sua explicação (útil para mostrar o erro comum que levou àquela resposta).';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('opcoes', TipoDeCampo.lista, obrigatorio: true, nota: '{texto, explica?}[]'),
        ParametroDeBloco('correta', TipoDeCampo.numero, nota: 'índice; dispensável com semResposta'),
        ParametroDeBloco('layout', TipoDeCampo.opcao, padrao: 'v', opcoes: ['v', 'h']),
        ParametroDeBloco('embaralhar', TipoDeCampo.bool, padrao: false),
      ];

  @override
  List<Problema> validar(DadosDaPergunta d, String caminho) {
    final p = super.validar(d, caminho);
    final n = _opcoes(d).length;
    final c = lerInteiro(d['correta']);
    if (!d.semResposta && (c == null || c < 0 || c >= n)) p.add(Problema('$caminho.correta', 'precisa ser um índice de 0 a ${n - 1}', grave: true));
    return p;
  }

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _EscolhaUnica(d: d, c: c, imagem: false);
}

class _EscolhaUnica extends StatefulWidget {
  const _EscolhaUnica({required this.d, required this.c, required this.imagem});
  final DadosDaPergunta d;
  final ControleDaPergunta c;
  final bool imagem;

  @override
  State<_EscolhaUnica> createState() => _EscolhaUnicaState();
}

class _EscolhaUnicaState extends State<_EscolhaUnica> {
  int? _sel;
  int? _certa; // alternativa mostrada como certa
  bool? _okDaEscolha;
  late final List<int> _ordem;

  @override
  void initState() {
    super.initState();
    final d = widget.d;
    final n = _opcoes(d).length;
    final base = [for (var i = 0; i < n; i++) i];
    _ordem = lerBool(d['embaralhar']) ? embaralhar(base, d.semente) : base;
    _sel = lerInteiro(widget.c.salvo?['estado']);
    widget.c.verificar = _verificar;
    widget.c.revelar = () => setState(() => _certa = lerInteiro(d['correta']));
    widget.c.addListener(_recarrega);
    if (widget.c.salvo?['feito'] == true) {
      final ok = widget.c.salvo?['ok'];
      _okDaEscolha = ok is bool ? ok : null;
      if (ok == false) _certa = lerInteiro(d['correta']);
    }
  }

  void _recarrega() => setState(() {});

  @override
  void dispose() {
    widget.c.removeListener(_recarrega);
    super.dispose();
  }

  ResultadoDaPergunta _verificar() {
    final d = widget.d;
    if (_sel == null) return const ResultadoDaPergunta.faltou('Escolha uma alternativa.');
    final o = _opcoes(d)[_sel!];
    final ok = d.semResposta ? null : _sel == lerInteiro(d['correta']);
    setState(() => _okDaEscolha = ok);
    return ResultadoDaPergunta(ok: ok, msg: explicacaoDaOpcao(o) ?? '', valor: widget.imagem ? _rotulo(o, _sel!) : textoDaOpcao(o), estado: _sel, explicacao: true);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final horizontal = lerTexto(d['layout']) == 'h';
    final travado = widget.c.travado;
    final opcoes = _opcoes(d);
    Widget opcao(int pos) {
      final i = _ordem[pos];
      var estado = EstadoDaOpcao.normal;
      if (_sel == i) {
        estado = _okDaEscolha == null ? EstadoDaOpcao.escolhida : (_okDaEscolha! ? EstadoDaOpcao.certa : EstadoDaOpcao.errada);
      }
      if (_certa == i && _sel != i) estado = EstadoDaOpcao.certa;
      if (widget.imagem) {
        return _OpcaoImagem(
          opcao: lerMapa(opcoes[i]),
          rotulo: _rotulo(opcoes[i], i),
          estado: estado,
          semente: d.semente + i,
          aoTocar: travado
              ? null
              : () {
                  AmbienteDaLicao.tocar(context, _toque);
                  setState(() {
                    _sel = i;
                    _okDaEscolha = null;
                  });
                },
        );
      }
      return OpcaoDeResposta(
        texto: textoDaOpcao(opcoes[i]),
        marcador: String.fromCharCode(65 + pos),
        estado: estado,
        semente: d.semente + i,
        compacta: horizontal,
        aoTocar: travado
            ? null
            : () {
                AmbienteDaLicao.tocar(context, _toque);
                setState(() {
                  _sel = i;
                  _okDaEscolha = null;
                });
              },
      );
    }

    final lista = [for (var p = 0; p < _ordem.length; p++) opcao(p)];
    if (widget.imagem) {
      return LayoutBuilder(builder: (context, k) {
        final colunas = k.maxWidth >= 360 ? 2 : 1;
        final w = (k.maxWidth - 10 * (colunas - 1)) / colunas;
        return Wrap(spacing: 10, runSpacing: 10, children: [for (final o in lista) SizedBox(width: w, child: o)]);
      });
    }
    if (horizontal) return Wrap(spacing: 8, runSpacing: 8, children: lista);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < lista.length; i++) Padding(padding: EdgeInsets.only(top: i == 0 ? 0 : 8), child: lista[i]),
    ]);
  }
}

const _toque = Efeito.alternar;

String _rotulo(Object? o, int i) => (o is Map ? lerTexto(o['rotulo']) : null) ?? 'opção ${i + 1}';

/// Alternativa em imagem (ilustração do catálogo, arquivo ou personagem) com rótulo.
class _OpcaoImagem extends StatelessWidget {
  const _OpcaoImagem({required this.opcao, required this.rotulo, required this.estado, required this.semente, this.aoTocar});
  final Map<String, Object?> opcao;
  final String rotulo;
  final EstadoDaOpcao estado;
  final int semente;
  final VoidCallback? aoTocar;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final svg = opcao['svg'];
    final id = lerTexto(opcao['imagem']) ?? lerTexto(opcao['arquivo']) ?? (svg is List && svg.isNotEmpty ? 'svg:${svg.first}-${svg.skip(1).join('-')}' : (svg != null ? 'svg:$svg' : null));
    final img = imagemDe(context, id);
    final (fundo, borda) = switch (estado) {
      EstadoDaOpcao.escolhida => (c.roxo.withValues(alpha: .12), c.roxo),
      EstadoDaOpcao.certa => (c.ok, c.okBorda),
      EstadoDaOpcao.errada => (c.ruim, c.vermelho),
      EstadoDaOpcao.normal => (c.cartao, c.linha),
    };
    return Semantics(
      button: aoTocar != null,
      selected: estado == EstadoDaOpcao.escolhida,
      label: rotulo,
      child: GestureDetector(
        onTap: aoTocar,
        child: Moldura(
          fundo: fundo,
          borda: borda,
          larguraBorda: estado == EstadoDaOpcao.normal ? 1.6 : 2.6,
          raio: 14,
          semente: semente,
          padding: const EdgeInsets.all(8),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            AspectRatio(
              aspectRatio: 4 / 3,
              child: img == null
                  ? ImagemReservada(nome: id?.replaceFirst('svg:', '') ?? 'imagem', proporcao: 4 / 3)
                  : ClipRRect(borderRadius: BorderRadius.circular(8), child: Image(image: img, fit: BoxFit.contain)),
            ),
            const SizedBox(height: 6),
            Text(rotulo, style: FonteBloco.titulo.estilo(tamanho: 14, cor: c.tinta, peso: FontWeight.w700)),
          ]),
        ),
      ),
    );
  }
}

/// Alternativas em imagem: o mesmo comportamento da escolha única.
class ModoImagem extends ModoDePergunta {
  const ModoImagem();
  @override
  String get modo => 'imagem';
  @override
  String get nome => 'Alternativas em imagem';
  @override
  String get descricao => 'Mesmo comportamento da escolha única, com imagens.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('opcoes', TipoDeCampo.lista, obrigatorio: true, nota: '{svg|imagem, rotulo?, explica?}[]'),
        ParametroDeBloco('correta', TipoDeCampo.numero, obrigatorio: true, nota: 'índice'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _EscolhaUnica(d: d, c: c, imagem: true);
}

/// Várias corretas: marca todas que valem.
class ModoMultipla extends ModoDePergunta {
  const ModoMultipla();
  @override
  String get modo => 'multipla';
  @override
  String get nome => 'Várias corretas';
  @override
  String get descricao => 'O aluno marca todas que valem. O feedback diz quantas acertou.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('opcoes', TipoDeCampo.lista, obrigatorio: true, nota: '{texto}[]'),
        ParametroDeBloco('corretas', TipoDeCampo.lista, obrigatorio: true, nota: 'índice[]'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _Multipla(d: d, c: c);
}

class _Multipla extends StatefulWidget {
  const _Multipla({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_Multipla> createState() => _MultiplaState();
}

class _MultiplaState extends State<_Multipla> {
  final _sel = <int>{};
  Set<int>? _certas;
  bool _conferido = false;

  Set<int> get _gabarito => {for (final i in lerLista(widget.d['corretas'])) ?lerInteiro(i)};

  @override
  void initState() {
    super.initState();
    widget.c.verificar = _verificar;
    widget.c.revelar = () => setState(() => _certas = _gabarito);
    widget.c.addListener(_recarrega);
    for (final i in lerLista(widget.c.salvo?['estado'])) {
      final n = lerInteiro(i);
      if (n != null) _sel.add(n);
    }
    if (widget.c.salvo?['feito'] == true) {
      _conferido = true;
      if (widget.c.salvo?['ok'] == false) _certas = _gabarito;
    }
  }

  void _recarrega() => setState(() {});

  @override
  void dispose() {
    widget.c.removeListener(_recarrega);
    super.dispose();
  }

  ResultadoDaPergunta _verificar() {
    if (_sel.isEmpty) return const ResultadoDaPergunta.faltou('Marque pelo menos uma.');
    final g = _gabarito;
    final ok = g.length == _sel.length && g.containsAll(_sel);
    final certas = _sel.where(g.contains).length;
    final errada = _sel.any((i) => !g.contains(i));
    setState(() => _conferido = true);
    final opcoes = _opcoes(widget.d);
    return ResultadoDaPergunta(
      ok: ok,
      msg: ok ? '' : 'Você marcou $certas de ${g.length} corretas${errada ? ' e alguma errada' : ''}.',
      valor: [for (final i in (_sel.toList()..sort())) textoDaOpcao(opcoes[i])].join(', '),
      estado: _sel.toList()..sort(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final opcoes = _opcoes(d);
    final g = _gabarito;
    final c = TemaBlocos.coresDe(context);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('Marque todas as corretas.', style: TextStyle(fontSize: (DefaultTextStyle.of(context).style.fontSize ?? 17) * .85, color: c.suave)),
      const SizedBox(height: 8),
      for (var i = 0; i < opcoes.length; i++)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
          child: OpcaoDeResposta(
            texto: textoDaOpcao(opcoes[i]),
            marcador: _sel.contains(i) ? '✓' : '',
            semente: d.semente + i,
            estado: _certas?.contains(i) == true && !_sel.contains(i)
                ? EstadoDaOpcao.certa
                : _sel.contains(i)
                    ? (_conferido ? (g.contains(i) ? EstadoDaOpcao.certa : EstadoDaOpcao.errada) : EstadoDaOpcao.escolhida)
                    : EstadoDaOpcao.normal,
            aoTocar: widget.c.travado
                ? null
                : () {
                    AmbienteDaLicao.tocar(context, _toque);
                    setState(() {
                      _conferido = false;
                      _sel.contains(i) ? _sel.remove(i) : _sel.add(i);
                    });
                  },
          ),
        ),
    ]);
  }
}

/// Verdadeiro ou falso: uma ou várias afirmações.
class ModoVF extends ModoDePergunta {
  const ModoVF();
  @override
  String get modo => 'vf';
  @override
  String get nome => 'Verdadeiro ou falso';
  @override
  String get descricao => 'Uma ou várias afirmações. Depois de responder, cada linha mostra o porquê.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('afirmacoes', TipoDeCampo.lista, obrigatorio: true, nota: '{texto, v, explica?}[]'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _VF(d: d, c: c);
}

class _VF extends StatefulWidget {
  const _VF({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_VF> createState() => _VFState();
}

class _VFState extends State<_VF> {
  final _resp = <int, bool>{};
  bool _conferido = false;
  bool _mostraTudo = false;

  List<Object?> get _afirmacoes => lerLista(widget.d['afirmacoes']);
  bool _v(int i) => lerBool(lerMapa(_afirmacoes[i])['v']);

  @override
  void initState() {
    super.initState();
    widget.c.verificar = _verificar;
    widget.c.revelar = () => setState(() => _mostraTudo = true);
    widget.c.addListener(_recarrega);
    final s = lerMapa(widget.c.salvo?['estado']);
    for (final e in s.entries) {
      final i = int.tryParse(e.key);
      if (i != null) _resp[i] = lerBool(e.value);
    }
    if (widget.c.salvo?['feito'] == true) {
      _conferido = true;
      _mostraTudo = true;
    }
  }

  void _recarrega() => setState(() {});

  @override
  void dispose() {
    widget.c.removeListener(_recarrega);
    super.dispose();
  }

  ResultadoDaPergunta _verificar() {
    final n = _afirmacoes.length;
    if (_resp.length < n) return const ResultadoDaPergunta.faltou('Responda todas as linhas.');
    var certas = 0;
    for (var i = 0; i < n; i++) {
      if (_resp[i] == _v(i)) certas++;
    }
    setState(() {
      _conferido = true;
      _mostraTudo = true;
    });
    return ResultadoDaPergunta(ok: certas == n, msg: '$certas de $n certas.', valor: '$certas de $n', estado: {for (final e in _resp.entries) '${e.key}': e.value});
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    Widget botao(int i, bool valor) {
      final marcado = _resp[i] == valor;
      var estado = EstadoDaOpcao.normal;
      if (marcado) {
        estado = !_conferido ? EstadoDaOpcao.escolhida : (_resp[i] == _v(i) ? EstadoDaOpcao.certa : EstadoDaOpcao.errada);
      } else if (_mostraTudo && _resp[i] != _v(i) && valor == _v(i)) {
        estado = EstadoDaOpcao.certa;
      }
      return SizedBox(
        width: 64,
        child: OpcaoDeResposta(
          texto: '',
          marcador: valor ? 'V' : 'F',
          estado: estado,
          semente: widget.d.semente + i * 2 + (valor ? 1 : 0),
          compacta: true,
          aoTocar: widget.c.travado
              ? null
              : () {
                  AmbienteDaLicao.tocar(context, _toque);
                  setState(() {
                    _conferido = false;
                    _resp[i] = valor;
                  });
                },
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < _afirmacoes.length; i++)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(child: TextoRico(textoDaOpcao(_afirmacoes[i]))),
              const SizedBox(width: 10),
              botao(i, true),
              const SizedBox(width: 6),
              botao(i, false),
            ]),
            if (_mostraTudo && explicacaoDaOpcao(_afirmacoes[i]) != null)
              Padding(padding: const EdgeInsets.only(top: 4), child: TextoRico(explicacaoDaOpcao(_afirmacoes[i])!, estilo: TextStyle(fontSize: corpo * .88, color: c.suave))),
          ]),
        ),
    ]);
  }
}

/// Enquete: palpite sem resposta certa, mostra o que outros responderam.
class ModoEnquete extends ModoDePergunta {
  const ModoEnquete();
  @override
  String get modo => 'enquete';
  @override
  String get nome => 'Palpite (sem resposta certa)';
  @override
  String get descricao => 'Pergunta de opinião antes do conteúdo. Mostra o que outros alunos responderam.';
  @override
  bool get automatico => true;
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('opcoes', TipoDeCampo.lista, obrigatorio: true, nota: 'texto[]'),
        ParametroDeBloco('resultados', TipoDeCampo.lista, nota: '%[]; no app, calculado'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _Enquete(d: d, c: c);
}

class _Enquete extends StatefulWidget {
  const _Enquete({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_Enquete> createState() => _EnqueteState();
}

class _EnqueteState extends State<_Enquete> {
  int? _sel;

  @override
  void initState() {
    super.initState();
    _sel = lerInteiro(widget.c.salvo?['estado']);
    widget.c.addListener(() => mounted ? setState(() {}) : null);
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.d;
    final c = TemaBlocos.coresDe(context);
    final opcoes = _opcoes(d);
    final res = [for (final r in lerLista(d['resultados'])) lerNumero(r) ?? 0];
    final mostra = widget.c.travado;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      for (var i = 0; i < opcoes.length; i++)
        Padding(
          padding: EdgeInsets.only(top: i == 0 ? 0 : 8),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: mostra
                ? null
                : () {
                    AmbienteDaLicao.tocar(context, _toque);
                    setState(() => _sel = i);
                    widget.c.responder(textoDaOpcao(opcoes[i]), estado: i);
                  },
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Stack(children: [
                Positioned.fill(child: Container(decoration: BoxDecoration(color: c.cartao, borderRadius: BorderRadius.circular(14), border: Border.all(color: _sel == i ? c.roxo : c.linha, width: _sel == i ? 2.4 : 1.6)))),
                if (mostra && i < res.length)
                  Positioned.fill(
                    child: FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: (res[i] / 100).clamp(0, 1),
                      child: Container(decoration: BoxDecoration(color: c.roxo.withValues(alpha: _sel == i ? .3 : .16), borderRadius: BorderRadius.circular(14))),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  child: Row(children: [
                    Expanded(child: TextoRico(textoDaOpcao(opcoes[i]))),
                    if (mostra && i < res.length) Text('${res[i].round()}%', style: FonteBloco.titulo.estilo(tamanho: 15, cor: c.roxoTexto, peso: FontWeight.w700)),
                  ]),
                ),
              ]),
            ),
          ),
        ),
    ]);
  }
}

/// Escala de cinco carinhas, sempre sem resposta certa.
class ModoEscala extends ModoDePergunta {
  const ModoEscala();
  @override
  String get modo => 'escala';
  @override
  String get nome => 'Escala de carinhas';
  @override
  String get descricao => 'Cinco carinhas para medir confiança ou humor. Sempre sem resposta certa.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('rotulos', TipoDeCampo.lista, nota: 'texto[5]; legenda de cada carinha'),
      ];

  @override
  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c) => _Escala(d: d, c: c);
}

class _Escala extends StatefulWidget {
  const _Escala({required this.d, required this.c});
  final DadosDaPergunta d;
  final ControleDaPergunta c;

  @override
  State<_Escala> createState() => _EscalaState();
}

class _EscalaState extends State<_Escala> {
  int? _sel;

  /// Do pior ao melhor: o Moore bravo, preocupado, entediado, feliz e surpreso de alegria.
  static const _expressoes = ['bravo', 'preocupado', 'tedio', 'feliz', 'surpreso'];

  @override
  void initState() {
    super.initState();
    _sel = lerInteiro(widget.c.salvo?['estado']);
    widget.c.verificar = () => _sel == null ? const ResultadoDaPergunta.faltou('Toque numa carinha.') : ResultadoDaPergunta(valor: _sel! + 1, estado: _sel);
    widget.c.addListener(() => mounted ? setState(() {}) : null);
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final rotulos = [for (final r in lerLista(widget.d['rotulos'])) lerTexto(r) ?? ''];
    final nomes = rotulos.length == 5 ? rotulos : const ['nada', '', '', '', 'muito'];
    return Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
      for (var i = 0; i < 5; i++)
        Expanded(
          child: Semantics(
            button: true,
            selected: _sel == i,
            label: '${i + 1} de 5 ${nomes[i]}',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: widget.c.travado
                  ? null
                  : () {
                      AmbienteDaLicao.tocar(context, _toque);
                      setState(() => _sel = i);
                    },
              child: Column(children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _sel == i ? c.roxo.withValues(alpha: .18) : const Color(0x00000000),
                    border: Border.all(color: _sel == i ? c.roxo : const Color(0x00000000), width: 2.6),
                  ),
                  child: Opacity(opacity: _sel == null || _sel == i ? 1 : .55, child: ImagemDoPersonagem(quem: 'moore', expressao: _expressoes[i], largura: _sel == i ? 60 : 52)),
                ),
                const SizedBox(height: 4),
                Text(nomes[i], textAlign: TextAlign.center, style: TextStyle(fontSize: corpo * .72, color: c.suave)),
              ]),
            ),
          ),
        ),
    ]);
  }
}
