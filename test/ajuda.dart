import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moore_blocos/moore_blocos.dart';

Map<String, Object?> lerFixture(String nome) => (jsonDecode(File('test/fixtures/$nome').readAsStringSync()) as Map).cast<String, Object?>();

final catalogo = lerFixture('catalogo.json');

/// Exemplos do catálogo: (tipo, rótulo, JSON do bloco).
Iterable<(String, String, Map<String, Object?>)> exemplosDoCatalogo() sync* {
  for (final b in (catalogo['blocos'] as List).cast<Map>()) {
    for (final e in (b['exemplos'] as List).cast<Map>()) {
      yield (b['tipo'] as String, e['rotulo'] as String, (e['bloco'] as Map).cast<String, Object?>());
    }
  }
}

/// Monta [filho] com tema, ambiente e um Overlay (para os balões).
Widget montar(
  Widget filho, {
  bool escuro = false,
  bool rascunho = true,
  RegistroDeBlocos? registro,
  EstadoDaLicao? estado,
  Size tamanho = const Size(400, 900),
}) =>
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(size: tamanho),
        child: AmbienteDaLicao(
          registro: registro ?? registroDeBlocosPadrao(),
          estado: estado,
          child: TemaBlocos.padrao(
            escuro: escuro,
            rascunho: rascunho,
            // Chave nova a cada montagem: o Overlay só lê initialEntries uma vez.
            child: Overlay(
              key: UniqueKey(),
              initialEntries: [
                OverlayEntry(
                  builder: (context) => DefaultTextStyle(
                    style: FonteBloco.leitura.estilo(cor: TemaBlocos.coresDe(context).tinta),
                    child: Align(alignment: Alignment.topLeft, child: SizedBox(width: tamanho.width, child: filho)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

/// Bloco solto a partir do JSON.
Widget bloco(Map<String, Object?> json) => SingleChildScrollView(child: BlocoView(Bloco.deJson(json)));

/// Falha se o pump deixou exceção (inclusive overflow).
void semErros(WidgetTester t, String onde) {
  final e = t.takeException();
  if (e != null) fail('$onde: $e');
}
