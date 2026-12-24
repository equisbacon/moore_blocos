import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../blocos/quadrinhos/poses.dart';
import '../blocos/redes/pessoas.dart';
import '../modelo/bloco.dart';
import '../tema/cores_blocos.dart';

/// Bloco montado em código a partir dos dados de uma página (o post do
/// feed, o vídeo da página de vídeo).
Bloco blocoDe(String tipo, Map<String, Object?> dados, {String id = ''}) => Bloco(id: id, tipo: tipo, dados: dados);

/// Figura do personagem para o id de pose do catálogo (`matB`, `ferB`,
/// `mooDorm`, `teo`...) ou para uma chave de corpo inteiro (`f_point`).
/// Quem não tem corpo no pacote (Téo, seu Antônio...) vira a foto redonda.
Widget figuraDaPose(BuildContext context, String? id, {String? quem, double largura = 160}) {
  final k = (id ?? '').trim().toLowerCase();
  String? q = quem?.trim().toLowerCase();
  if (k.startsWith('mat') || k.startsWith('m_')) {
    q = 'matheus';
  } else if (k.startsWith('fer') || k.startsWith('f_')) {
    q = 'fernanda';
  } else if (k.startsWith('moo') || k.startsWith('c_')) {
    q = 'moore';
  } else if (k.startsWith('d_')) {
    q = 'entregador';
  } else if (k.startsWith('teo')) {
    q = 'teo';
  } else if (k.startsWith('ant')) {
    q = 'antonio';
  } else if (k.startsWith('ivo')) {
    q = 'ivone';
  } else if (k.startsWith('ger')) {
    q = 'geraldo';
  } else if (k.startsWith('new')) {
    q = 'newton';
  }
  final chave = q == null ? null : chaveDaPose(q, k);
  if (chave != null) return PoseNaMoldura(chave: chave, largura: largura);
  return AvatarDePessoa(q ?? quem, tamanho: largura * .6);
}

/// `linear-gradient(160deg,#8A53FF,#3B1F8C)` ou uma cor lisa do catálogo.
/// Sem entender o texto, devolve [reserva].
Gradient gradienteCss(String? css, {required Gradient reserva}) {
  final s = (css ?? '').trim();
  if (s.isEmpty) return reserva;
  final m = RegExp(r'^linear-gradient\((.*)\)$', dotAll: true).firstMatch(s);
  if (m == null) {
    final cor = lerCorCss(s);
    return cor == null ? reserva : LinearGradient(colors: [cor, cor]);
  }
  // Separa por vírgulas fora de parênteses (rgb(…) tem vírgulas dentro).
  final partes = <String>[];
  var fundo = 0, ini = 0;
  final txt = m[1]!;
  for (var i = 0; i < txt.length; i++) {
    final ch = txt[i];
    if (ch == '(') fundo++;
    if (ch == ')') fundo--;
    if (ch == ',' && fundo == 0) {
      partes.add(txt.substring(ini, i).trim());
      ini = i + 1;
    }
  }
  partes.add(txt.substring(ini).trim());
  var graus = 180.0;
  if (partes.isNotEmpty && partes.first.endsWith('deg')) {
    graus = double.tryParse(partes.removeAt(0).replaceAll('deg', '')) ?? 180;
  }
  final cores = <Color>[];
  for (final p in partes) {
    final cor = lerCorCss(p.split(RegExp(r'\s+(?=\d+%?$)')).first);
    if (cor != null) cores.add(cor);
  }
  if (cores.length < 2) return reserva;
  final a = graus * math.pi / 180;
  final dx = math.sin(a), dy = -math.cos(a);
  return LinearGradient(begin: Alignment(-dx, -dy), end: Alignment(dx, dy), colors: cores);
}
