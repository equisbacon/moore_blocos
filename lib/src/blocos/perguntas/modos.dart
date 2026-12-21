import 'modo.dart';
import 'modos_escolha.dart';
import 'modos_resposta.dart';

/// Modos de pergunta prontos, na ordem do catálogo.
const modosDePergunta = <String, ModoDePergunta>{
  'unica': ModoUnica(),
  'multipla': ModoMultipla(),
  'vf': ModoVF(),
  'numero': ModoNumero(),
  'texto': ModoTexto(),
  'estimativa': ModoEstimativa(),
  'enquete': ModoEnquete(),
  'aberta': ModoAberta(),
  'escala': ModoEscala(),
};

final nomesDosModos = modosDePergunta.keys.toList();
