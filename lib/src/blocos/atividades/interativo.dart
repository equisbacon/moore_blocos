import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart';

import '../../licao/ambiente.dart';
import '../../licao/estado.dart';
import '../../modelo/bloco.dart';
import '../../registro/bloco_view.dart';
import '../../registro/definicao.dart';

/// Bloco `interativo` (e o antigo `simulacao`): um motor do moore-engine.
///
/// O JSON vai inteiro para [BlocoInterativo.deJson]; a validação dos
/// parâmetros é a do próprio motor. Variáveis da lição entram e saem
/// (`saidas`) pelo [EstadoDaLicao]; o estado do motor fica salvo a cada
/// evento e ao sair da tela.
class DefInterativo extends DefinicaoDeBloco {
  const DefInterativo();
  @override
  String get tipo => 'interativo';
  @override
  String get nome => 'Interativo';
  @override
  String get grupo => 'Atividades';
  @override
  String get descricao => 'Motor registrado no moore-engine (componente + versão + parâmetros). Sem estilo, o palco sai no rascunho.';
  @override
  List<String> get apelidos => const ['simulacao'];
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('componente', TipoDeCampo.texto, obrigatorio: true, nota: 'ex.: moore/area-na-grade'),
        ParametroDeBloco('versao', TipoDeCampo.texto, padrao: '^1'),
        ParametroDeBloco('modo', TipoDeCampo.opcao, padrao: 'explorar', opcoes: ['explorar', 'desafio', 'demo', 'aposta', 'laboratorio', 'corrija']),
        ParametroDeBloco('nivel', TipoDeCampo.opcao, padrao: 'basico', opcoes: ['basico', 'intermediario', 'aprofundado']),
        ParametroDeBloco('estilo', TipoDeCampo.texto, nota: 'estilo do palco; sem valor = rascunho'),
        ParametroDeBloco('pergunta', TipoDeCampo.textoRico),
        ParametroDeBloco('parametros', TipoDeCampo.objeto),
        ParametroDeBloco('dicas', TipoDeCampo.lista),
        ParametroDeBloco('solucao', TipoDeCampo.objeto),
        ParametroDeBloco('saidas', TipoDeCampo.objeto, nota: 'valor do evento → variável da lição'),
        ParametroDeBloco('personagem', TipoDeCampo.texto),
        ParametroDeBloco('erros', TipoDeCampo.lista, nota: 'padrões de erro provável {quando, fala, dica}'),
      ];

  @override
  List<Problema> validar(Bloco b, String caminho) {
    final p = super.validar(b, caminho);
    if (b.json == null || b['componente'] == null) return p;
    try {
      BlocoInterativo.deJson({...b.json!, 'type': 'interativo'});
    } on Object catch (e) {
      p.add(Problema(caminho, 'JSON do interativo inválido: $e', grave: true));
    }
    return p;
  }

  @override
  Widget construir(BuildContext context, Bloco b) {
    try {
      final bloco = BlocoInterativo.deJson({...?b.json, 'type': 'interativo', 'id': b.id, 'data': b.dados});
      return InterativoDoBloco(bloco: bloco);
    } on Object catch (e) {
      return AvisoDeBloco('Interativo com JSON inválido: $e');
    }
  }
}

class InterativoDoBloco extends StatefulWidget {
  const InterativoDoBloco({super.key, required this.bloco});
  final BlocoInterativo bloco;

  @override
  State<InterativoDoBloco> createState() => _InterativoDoBlocoState();
}

class _InterativoDoBlocoState extends State<InterativoDoBloco> {
  final _controlador = ControladorInterativo();
  AmbienteDaLicao? _ambiente;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ambiente = AmbienteDaLicao.maybeDe(context);
  }

  void _guardar() {
    final a = _ambiente;
    if (a == null || !_controlador.anexado) return;
    a.estado.salvar(widget.bloco.id, _controlador.estado());
  }

  @override
  void deactivate() {
    // Pai desativa antes dos filhos: o motor ainda está anexado aqui.
    _guardar();
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    final a = _ambiente ?? AmbienteDaLicao.de(context);
    return InterativoMoore(
      bloco: widget.bloco,
      registro: a.motores,
      sons: a.sons,
      controlador: _controlador,
      salvo: a.estado.salvo(widget.bloco.id),
      variaveis: a.estado.variaveis,
      aoEvento: (e) {
        _guardar();
        a.estado.emitir(EventoDaLicao(widget.bloco.id, e.tipo, correto: e.correto, valores: e.valores));
        // O motor pode emitir no meio de um quadro: o aviso vai depois dele.
        if (widget.bloco.saidas.isNotEmpty) Future.microtask(a.estado.avisar);
      },
    );
  }
}
