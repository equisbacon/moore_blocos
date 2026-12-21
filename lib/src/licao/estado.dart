import 'dart:async';

import 'package:flutter/foundation.dart';

/// Evento de um bloco: resposta, marcação, interação, revelação...
///
/// [tipo] segue o do motor quando vem de um interativo (`mudou`,
/// `resultado`, `concluido`, `dica`, `gesto`) e ganha os dos blocos
/// (`marcou`, `completou`, `revelou`, `abriu-termo`, `abriu-dica`).
class EventoDaLicao {
  const EventoDaLicao(this.bloco, this.tipo, {this.correto, this.valores = const {}});

  final String bloco;
  final String tipo;
  final bool? correto;
  final Map<String, Object?> valores;

  Map<String, Object?> toJson() => {'bloco': bloco, 'tipo': tipo, 'correto': ?correto, 'valores': valores};

  @override
  String toString() => 'EventoDaLicao($bloco, $tipo${correto == null ? '' : ', $correto'}, $valores)';
}

/// Estado vivo de uma lição: variáveis (`{{palpite}}`), o salvo de cada
/// bloco (checklist marcado, interativo como estava) e os eventos.
///
/// O app guarda [toJson] no progresso do aluno e devolve em [deJson].
class EstadoDaLicao extends ChangeNotifier {
  EstadoDaLicao({Map<String, Object?>? variaveis, Map<String, Map<String, Object?>>? salvos, Set<String>? paginasVistas})
      : variaveis = variaveis ?? {},
        _salvos = salvos ?? {},
        paginasVistas = paginasVistas ?? {};

  factory EstadoDaLicao.deJson(Map<String, Object?> j) => EstadoDaLicao(
        variaveis: Map<String, Object?>.of((j['variaveis'] as Map?)?.cast<String, Object?>() ?? const {}),
        salvos: {
          for (final e in ((j['salvos'] as Map?) ?? const {}).entries)
            if (e.value is Map) '${e.key}': (e.value as Map).cast<String, Object?>(),
        },
        paginasVistas: {for (final p in (j['paginasVistas'] as List?) ?? const []) '$p'},
      );

  /// Variáveis da lição. Mapa mutável: os interativos escrevem nele direto
  /// (`saidas`); chame [avisar] depois para o texto se atualizar.
  final Map<String, Object?> variaveis;
  final Map<String, Map<String, Object?>> _salvos;

  /// Páginas já abertas: ao voltar nelas, nada de cascata nem bloco a bloco.
  final Set<String> paginasVistas;

  final _eventos = StreamController<EventoDaLicao>.broadcast();
  final List<EventoDaLicao> historico = [];

  Stream<EventoDaLicao> get eventos => _eventos.stream;

  Map<String, Object?>? salvo(String bloco) => _salvos[bloco];

  void salvar(String bloco, Map<String, Object?> valor) {
    if (bloco.isEmpty) return;
    _salvos[bloco] = valor;
  }

  void definir(String variavel, Object? valor) {
    if (variaveis[variavel] == valor) return;
    variaveis[variavel] = valor;
    notifyListeners();
  }

  void emitir(EventoDaLicao e) {
    historico.add(e);
    if (historico.length > 500) historico.removeAt(0);
    _eventos.add(e);
  }

  /// Avisa quem mostra variáveis que algo mudou.
  void avisar() => notifyListeners();

  Map<String, Object?> toJson() => {
        'variaveis': variaveis,
        'salvos': _salvos,
        'paginasVistas': paginasVistas.toList(),
      };

  @override
  void dispose() {
    _eventos.close();
    super.dispose();
  }
}
