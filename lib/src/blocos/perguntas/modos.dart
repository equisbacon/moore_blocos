import 'modo.dart';
import 'modos_arranjo.dart';
import 'modos_escolha.dart';
import 'modos_lacunas.dart';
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
  'imagem': ModoImagem(),
  'expressao': ModoExpressao(),
  'lacuna': ModoLacuna(),
  'lacunaOpcoes': ModoLacunaOpcoes(),
  'arrastar': ModoArrastar(),
  'ordenar': ModoOrdenar(),
  'ligar': ModoLigar(),
  'classificar': ModoClassificar(),
  'clicarImagem': ModoClicarImagem(),
  'pontoGrafico': ModoPontoGrafico(),
};

final nomesDosModos = modosDePergunta.keys.toList();
