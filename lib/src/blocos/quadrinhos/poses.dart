import 'package:flutter/widgets.dart';

import '../../tema/fontes.dart';
import 'poses_hq.dart';

export 'poses_hq.dart' show PoseHQ, posesHQ;

/// Nomes de pose do catálogo (em português) para a chave de corpo inteiro.
const _humanas = {
  'fernanda': {
    'lado': 'f_side', 'normal': 'f_side', 'neutra': 'f_side', 'neutro': 'f_side',
    'desconfiada': 'f_skep', 'desconfiado': 'f_skep', 'cetica': 'f_skep', 'cética': 'f_skep',
    'entediada': 'f_dead', 'tedio': 'f_dead', 'tédio': 'f_dead',
    'sorrindo': 'f_smile', 'feliz': 'f_smile', 'sorriso': 'f_smile',
    'pensando': 'f_think', 'pensativa': 'f_think',
    'preocupada': 'f_worry', 'triste': 'f_worry',
    'guardanapo': 'f_nap', 'anotando': 'f_nap', 'orgulhosa': 'f_napproud',
    'celular': 'f_phone', 'celular_desconfiada': 'f_phonesk',
    'apontando': 'f_point', 'aponta': 'f_point',
    'convencida': 'f_grin', 'convencido': 'f_grin', 'sorrisao': 'f_grin', 'sorrisão': 'f_grin',
    'rindo': 'f_laugh', 'gargalhando': 'f_laugh',
    'surpresa': 'f_shock', 'surpreso': 'f_shock', 'gritando': 'f_shock', 'chocada': 'f_shock',
    'fatia': 'f_slice',
    'brava': 'f_angry', 'brabo': 'f_angry', 'bravo': 'f_angry',
  },
  'matheus': {
    'lado': 'm_flat', 'normal': 'm_flat', 'neutro': 'm_flat', 'neutra': 'm_flat',
    'celular': 'm_phone', 'celular_sorrindo': 'm_phonegrin',
    'convencido': 'm_smug', 'convencida': 'm_smug', 'desconfiado': 'm_smug', 'desconfiada': 'm_smug',
    'gritando': 'm_shout', 'grito': 'm_shout', 'brabo': 'm_shout', 'bravo': 'm_shout', 'brava': 'm_shout',
    'rindo': 'm_laugh', 'gargalhando': 'm_laugh',
    'sorrindo': 'm_grin', 'feliz': 'm_grin', 'sorrisao': 'm_grin', 'sorrisão': 'm_grin',
    'triste': 'm_sad', 'preocupado': 'm_sad', 'preocupada': 'm_sad',
    'surpreso': 'm_o', 'surpresa': 'm_o', 'apontando': 'm_o', 'aponta': 'm_o',
    'preguica': 'm_lazy', 'preguiça': 'm_lazy', 'entediado': 'm_lazy', 'entediada': 'm_lazy',
    'ombros': 'm_shrug', 'sei_la': 'm_shrug',
    'comemorando': 'm_cheer', 'vitoria': 'm_cheer', 'vitória': 'm_cheer',
    'fatia': 'm_slice', 'post': 'm_post',
  },
  'moore': {
    'dormindo': 'c_sleep', 'dorme': 'c_sleep',
    'espiando': 'c_peek', 'desconfiado': 'c_peek', 'desconfiada': 'c_peek',
    'planejando': 'c_plan', 'sentado': 'c_plan', 'normal': 'c_plan', 'pensando': 'c_plan',
    'feliz': 'c_happy', 'rindo': 'c_happy', 'contente': 'c_happy',
    'alerta': 'c_alert', 'surpreso': 'c_alert', 'surpresa': 'c_alert',
    'fome': 'c_hunger', 'faminto': 'c_hunger',
    'tedio': 'c_bored', 'tédio': 'c_bored', 'entediado': 'c_bored',
    'roubando': 'c_steal', 'ladrao': 'c_steal', 'ladrão': 'c_steal',
    // Nomes antigos do catálogo (ids de imagem do Moore).
    'moosent': 'c_plan', 'mooalert': 'c_alert', 'moodorm': 'c_sleep', 'moosleep': 'c_sleep', 'moodes': 'c_peek', 'moosurp': 'c_alert', 'mooderruba': 'c_steal',
  },
  'entregador': {'normal': 'd_box', 'caixa': 'd_box', 'sorrindo': 'd_box', 'calmo': 'd_box2', 'tranquilo': 'd_box2'},
};

const _padrao = {'fernanda': 'f_side', 'matheus': 'm_flat', 'moore': 'c_plan', 'entregador': 'd_box'};

/// Chave de corpo inteiro de [quem] na [pose] do JSON. Aceita a chave direta
/// (`f_point`), o nome em português (`apontando`) e, como último recurso, a
/// pose padrão do personagem. Null se [quem] não tem corpo no pacote.
String? chaveDaPose(String quem, String? pose) {
  final q = quem.toLowerCase();
  final mapa = _humanas[q];
  if (mapa == null) return null;
  final p = (pose ?? '').toLowerCase().trim();
  if (posesHQ.containsKey(p) && p.startsWith(q == 'moore' ? 'c_' : '${q[0]}_')) return p;
  return mapa[p] ?? _padrao[q];
}

/// Âncoras de uma pose colocada num quadro de 240 unidades de largura.
class GeoDoAtor {
  const GeoDoAtor({required this.s, required this.tx, required this.ty, required this.boca, required this.topo, required this.caixa});

  /// Escala (unidades do quadro por unidade do desenho).
  final double s;

  /// Canto do desenho original no quadro.
  final double tx, ty;

  /// Boca e topo da cabeça no quadro. O balão mira o topo.
  final Offset boca, topo;

  /// Retângulo que o recorte ocupa no quadro.
  final Rect caixa;
}

bool _deitado(String chave) => RegExp(r'sleep|bored|peek').hasMatch(chave);

/// Coloca [chave] com o pé em [x] no fundo de um quadro de altura [h]. Humanos
/// são busto (a cintura fica no fundo do quadro); gatos ficam sentados ou deitados.
GeoDoAtor geoDoAtor(String chave, double x, double h, {double? escala, double dy = 0, bool espelhar = false}) {
  final pose = posesHQ[chave]!;
  final humano = !chave.startsWith('c_');
  if (humano) {
    final s = escala ?? .42;
    final fer = chave.startsWith('f_') || chave.startsWith('d_');
    final topoX = fer ? 230.0 : 215.0, topoY = fer ? 40.0 : -20.0;
    final bocaX = fer ? 250.0 : 198.0, bocaY = fer ? 200.0 : 146.0;
    final ty = h - 410 * s + dy, tx = x - 225 * s;
    double fx(double v) => espelhar ? x - (v - 225) * s : tx + v * s;
    final esq = espelhar ? x - (pose.l + pose.w - 225) * s : tx + pose.l * s;
    return GeoDoAtor(
      s: s,
      tx: tx,
      ty: ty,
      boca: Offset(fx(bocaX), ty + bocaY * s),
      topo: Offset(fx(topoX), ty + topoY * s),
      caixa: Rect.fromLTWH(esq, ty + pose.t * s, pose.w * s, pose.h * s),
    );
  }
  final s = escala ?? .3;
  final d = _deitado(chave);
  final bx = d ? 310.0 : 290.0, by = d ? 540.0 : 536.0;
  final ty = h - dy - by * s, tx = x - bx * s;
  final hx = d ? 290.0 : 280.0, hy = d ? 165.0 : 55.0;
  double fx(double v) => espelhar ? x - (v - bx) * s : tx + v * s;
  final esq = espelhar ? x - (pose.l + pose.w - bx) * s : tx + pose.l * s;
  return GeoDoAtor(
    s: s,
    tx: tx,
    ty: ty,
    boca: Offset(fx(284), ty + (d ? 372 : 262) * s),
    topo: Offset(fx(hx), ty + hy * s),
    caixa: Rect.fromLTWH(esq, ty + pose.t * s, pose.w * s, pose.h * s),
  );
}

/// Corpo inteiro de [chave] no seu recorte, escalado para [largura].
class CorpoDeHQ extends StatelessWidget {
  const CorpoDeHQ({super.key, required this.chave, this.largura, this.altura, this.espelhar = false, this.semantica});
  final String chave;
  final double? largura, altura;
  final bool espelhar;
  final String? semantica;

  @override
  Widget build(BuildContext context) {
    Widget img = Image.asset(
      'assets/personagens/hq/$chave.webp',
      package: pacoteBlocos,
      width: largura,
      height: altura,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.medium,
      gaplessPlayback: true,
      semanticLabel: semantica,
      excludeFromSemantics: semantica == null,
    );
    if (espelhar) img = Transform.flip(flipX: true, child: img);
    return img;
  }
}

/// Moldura comum para trocar de pose sem a imagem pular (animação, personagem
/// interativo): todas as poses do mesmo personagem entram no mesmo retângulo,
/// alinhadas pela base e pelo centro do desenho original.
class PoseNaMoldura extends StatelessWidget {
  const PoseNaMoldura({super.key, required this.chave, this.largura = 160, this.espelhar = false});
  final String chave;
  final double largura;
  final bool espelhar;

  /// Retângulo de referência (unidades do desenho) por tipo de personagem.
  static Rect referencia(String chave) {
    if (chave.startsWith('c_')) return const Rect.fromLTWH(110, 40, 430, 520);
    return const Rect.fromLTWH(60, -40, 330, 470);
  }

  @override
  Widget build(BuildContext context) {
    final ref = referencia(chave);
    final k = largura / ref.width;
    final p = posesHQ[chave]!;
    return SizedBox(
      width: largura,
      height: ref.height * k,
      child: Stack(children: [
        Positioned(
          left: (p.l - ref.left) * k,
          top: (p.t - ref.top) * k,
          width: p.w * k,
          height: p.h * k,
          child: CorpoDeHQ(chave: chave, espelhar: espelhar),
        ),
      ]),
    );
  }
}
