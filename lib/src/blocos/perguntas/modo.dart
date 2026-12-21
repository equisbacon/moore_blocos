import 'package:flutter/widgets.dart';

import '../../comum/moldura.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

/// Dados de uma pergunta: o `data` do bloco, com atalhos.
class DadosDaPergunta {
  const DadosDaPergunta(this.bloco);
  final Bloco bloco;

  Map<String, Object?> get mapa => bloco.dados;
  Object? operator [](String k) => mapa[k];

  String get modo => lerTexto(mapa['modo']) ?? 'unica';

  /// Nome da variável da lição (`{{palpite}}`) e da revisão espaçada.
  String get id => lerTexto(mapa['id']) ?? bloco.id;

  bool get semResposta => mapa.containsKey('semResposta') ? lerBool(mapa['semResposta']) : (modo == 'escala' || modo == 'enquete');

  /// Semente estável para embaralhar sempre do mesmo jeito.
  int get semente => sementeDe(bloco.id.isEmpty ? id : bloco.id);
}

/// O que um modo devolve ao conferir.
///
/// [incompleto] é "faltou responder": mostra o aviso sem gastar tentativa.
/// [ok] nulo, sem [incompleto], é resposta sem certo e errado.
class ResultadoDaPergunta {
  const ResultadoDaPergunta({this.ok, this.msg = '', this.valor, this.estado, this.incompleto = false, this.explicacao = false});
  const ResultadoDaPergunta.faltou(this.msg)
      : ok = null,
        valor = null,
        estado = null,
        explicacao = false,
        incompleto = true;

  final bool? ok;
  final String msg;

  /// Guardado na variável `{{id}}` e no progresso.
  final Object? valor;

  /// O que o modo precisa para se reconstruir ao reabrir (índice escolhido...).
  final Object? estado;
  final bool incompleto;

  /// [msg] é a explicação da alternativa (já serve de elogio, sem "Isso!" na frente).
  final bool explicacao;
}

/// Ponte entre o quadro da pergunta (botões, feedback, tentativas) e o modo.
class ControleDaPergunta extends ChangeNotifier {
  ControleDaPergunta({this.salvo});

  /// O que ficou guardado numa visita anterior (`valor`, `ok`...).
  final Map<String, Object?>? salvo;

  bool _travado = false;
  bool get travado => _travado;
  set travado(bool v) {
    if (_travado == v) return;
    _travado = v;
    notifyListeners();
  }

  void travar() => travado = true;

  /// O modo põe aqui como conferir a resposta e como mostrá-la.
  ResultadoDaPergunta Function()? verificar;
  VoidCallback? revelar;

  /// Modos sem botão (enquete) respondem direto por aqui.
  void Function(Object? valor, {String? msg, Object? estado})? aoResponder;
  void responder(Object? valor, {String? msg, Object? estado}) => aoResponder?.call(valor, msg: msg, estado: estado);
}

/// Um modo de pergunta (escolha única, numérica, V ou F...).
abstract class ModoDePergunta {
  const ModoDePergunta();

  /// Valor de `data.modo`.
  String get modo;
  String get nome;
  String get descricao;
  List<ParametroDeBloco> get parametros;

  /// Sem botão Verificar: o toque já responde (enquete).
  bool get automatico => false;

  /// A autoavaliação ("acertei, quase, errei") fecha a pergunta (aberta).
  bool get autoavaliada => false;

  /// Texto do botão principal; null usa Verificar ou Continuar.
  String? get rotuloDoBotao => null;

  Widget construir(BuildContext context, DadosDaPergunta d, ControleDaPergunta c);

  /// Problemas do modo (campos obrigatórios e coerência).
  List<Problema> validar(DadosDaPergunta d, String caminho) => [
        for (final p in parametros)
          if (p.obrigatorio && d[p.nome] == null) Problema('$caminho.${p.nome}', 'obrigatório no modo $modo', grave: true),
      ];
}

// ---- peças visuais compartilhadas pelos modos ----

enum EstadoDaOpcao { normal, escolhida, certa, errada }

/// Alternativa tocável: letra ou caixinha, texto rico e cor pelo estado.
class OpcaoDeResposta extends StatelessWidget {
  const OpcaoDeResposta({super.key, required this.texto, required this.marcador, this.estado = EstadoDaOpcao.normal, this.aoTocar, this.semente = 1, this.compacta = false});
  final String texto;
  final String marcador;
  final EstadoDaOpcao estado;
  final VoidCallback? aoTocar;
  final int semente;
  final bool compacta;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final (fundo, borda) = switch (estado) {
      EstadoDaOpcao.escolhida => (c.roxo.withValues(alpha: .12), c.roxo),
      EstadoDaOpcao.certa => (c.ok, c.okBorda),
      EstadoDaOpcao.errada => (c.ruim, c.vermelho),
      EstadoDaOpcao.normal => (c.cartao, c.linha),
    };
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    return Semantics(
      button: aoTocar != null,
      selected: estado == EstadoDaOpcao.escolhida,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: aoTocar,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Moldura(
            fundo: fundo,
            borda: borda,
            larguraBorda: estado == EstadoDaOpcao.normal ? 1.6 : 2.4,
            raio: 14,
            semente: semente,
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: compacta ? 8 : 10),
            child: Row(mainAxisSize: compacta ? MainAxisSize.min : MainAxisSize.max, children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: marcador.length > 1 ? BoxShape.rectangle : BoxShape.circle,
                  color: estado == EstadoDaOpcao.normal ? c.roxo.withValues(alpha: .12) : borda,
                  borderRadius: marcador.length > 1 ? BorderRadius.circular(8) : null,
                ),
                child: Text(marcador, style: FonteBloco.titulo.estilo(tamanho: corpo * .8, cor: estado == EstadoDaOpcao.normal ? c.roxoTexto : const Color(0xFFFFFFFF), peso: FontWeight.w700, altura: 1)),
              ),
              const SizedBox(width: 10),
              if (compacta) TextoRico(texto) else Expanded(child: TextoRico(texto)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Embaralha com semente fixa (a mesma ordem a cada abertura).
List<T> embaralhar<T>(List<T> itens, int semente) {
  final a = [...itens];
  var s = semente.abs() % 233280 + 3;
  for (var i = a.length - 1; i > 0; i--) {
    s = (s * 9301 + 49297) % 233280;
    final j = (s / 233280 * (i + 1)).floor();
    final t = a[i];
    a[i] = a[j];
    a[j] = t;
  }
  return a;
}

/// Texto sem acento, minúsculo e sem espaço sobrando.
String normalizar(String s) {
  const de = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
  const para = 'aaaaaeeeeiiiiooooouuuucn';
  var r = s.toLowerCase();
  for (var i = 0; i < de.length; i++) {
    r = r.replaceAll(de[i], para[i]);
  }
  return r.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// Número digitado em pt-BR: aceita vírgula ou ponto.
double? lerNumeroDigitado(String s) => double.tryParse(s.replaceAll(RegExp(r'\s'), '').replaceAll(',', '.'));

/// Texto de uma opção que pode vir como texto puro ou `{texto, explica}`.
String textoDaOpcao(Object? o) => o is Map ? (lerTexto(o['texto']) ?? '') : (lerTexto(o) ?? '');
String? explicacaoDaOpcao(Object? o) => o is Map ? lerTexto(o['explica']) : null;
