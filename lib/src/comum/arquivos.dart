import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show pacoteMotor;

import '../licao/ambiente.dart';
import 'personagens.dart';

/// Imagem de um id do JSON. Ordem: o resolvedor do app, depois URL
/// (`https://`), `data:` em base64, `asset:caminho` e personagem
/// (`moore-feliz`, `mooDes`, `fernanda-rindo`). Null se nada servir.
ImageProvider? imagemDe(BuildContext context, String? id) {
  if (id == null || id.isEmpty) return null;
  final doApp = AmbienteDaLicao.maybeDe(context)?.arquivos?.call(id);
  if (doApp != null) return doApp;
  if (id.startsWith('http://') || id.startsWith('https://')) return NetworkImage(id);
  if (id.startsWith('data:')) {
    final virgula = id.indexOf(',');
    if (virgula > 0 && id.substring(0, virgula).contains('base64')) {
      try {
        return MemoryImage(base64Decode(id.substring(virgula + 1)));
      } on FormatException {
        return null;
      }
    }
    return null;
  }
  if (id.startsWith('asset:')) return AssetImage(id.substring(6));
  final m = RegExp(r'^(moore|moo|fernanda|matheus)[-_]?(.*)$', caseSensitive: false).firstMatch(id);
  if (m != null) {
    final quem = m[1]!.toLowerCase() == 'moo' ? 'moore' : m[1]!.toLowerCase();
    final exp = m[1]!.toLowerCase() == 'moo' ? id : m[2];
    final a = arquivoDoPersonagem(quem, exp);
    if (a != null) return AssetImage(a, package: pacoteMotor);
  }
  return null;
}
