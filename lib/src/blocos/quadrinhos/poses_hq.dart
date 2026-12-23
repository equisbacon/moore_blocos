// GERADO por tool/personagens_hq/gerar.py. Não editar à mão.
// Retângulo de cada recorte no sistema de coordenadas do SVG original
// (Fernanda e Matheus: x 0..450, y de -60 a 430, baseline da cintura em y=410;
// Moore e entregador: tela 600 x 600).

/// Posição do recorte de uma pose, em unidades do SVG original.
class PoseHQ {
  const PoseHQ(this.l, this.t, this.w, this.h);
  final double l, t, w, h;
}

/// Todas as poses de corpo que o pacote traz (assets/personagens/hq/CHAVE.webp).
const posesHQ = <String, PoseHQ>{
  'c_alert': PoseHQ(130.0, 47.3, 354.7, 502.7),
  'c_bored': PoseHQ(130.0, 157.3, 360.0, 394.7),
  'c_happy': PoseHQ(130.0, 47.3, 380.7, 502.7),
  'c_hunger': PoseHQ(130.0, 47.3, 380.7, 502.7),
  'c_peek': PoseHQ(130.0, 157.3, 360.0, 394.7),
  'c_plan': PoseHQ(130.0, 47.3, 380.7, 502.7),
  'c_sleep': PoseHQ(130.0, 157.3, 360.0, 394.7),
  'c_steal': PoseHQ(130.0, 47.3, 404.0, 502.7),
  'd_box': PoseHQ(126.7, 56.0, 231.3, 374.0),
  'd_box2': PoseHQ(126.7, 56.0, 231.3, 374.0),
  'f_angry': PoseHQ(132.0, 64.0, 200.7, 366.0),
  'f_dead': PoseHQ(132.0, 64.0, 181.3, 366.0),
  'f_grin': PoseHQ(132.0, 64.0, 200.7, 366.0),
  'f_laugh': PoseHQ(132.0, 64.0, 200.7, 366.0),
  'f_nap': PoseHQ(132.0, 64.0, 237.3, 366.0),
  'f_napproud': PoseHQ(132.0, 64.0, 237.3, 366.0),
  'f_napsk': PoseHQ(132.0, 64.0, 237.3, 366.0),
  'f_phone': PoseHQ(132.0, 64.0, 230.0, 366.0),
  'f_phonesk': PoseHQ(132.0, 64.0, 230.0, 366.0),
  'f_point': PoseHQ(132.0, 64.0, 270.0, 366.0),
  'f_shock': PoseHQ(132.0, 64.0, 181.3, 366.0),
  'f_side': PoseHQ(132.0, 64.0, 181.3, 366.0),
  'f_skep': PoseHQ(132.0, 64.0, 200.7, 366.0),
  'f_slice': PoseHQ(132.0, 64.0, 236.7, 366.0),
  'f_smile': PoseHQ(132.0, 64.0, 181.3, 366.0),
  'f_think': PoseHQ(132.0, 64.0, 190.0, 366.0),
  'f_worry': PoseHQ(132.0, 64.0, 190.0, 366.0),
  'm_cheer': PoseHQ(77.3, -25.3, 278.0, 455.3),
  'm_flat': PoseHQ(128.7, -25.3, 207.3, 455.3),
  'm_grin': PoseHQ(128.7, -25.3, 207.3, 455.3),
  'm_laugh': PoseHQ(128.7, -25.3, 207.3, 455.3),
  'm_lazy': PoseHQ(62.7, -25.3, 326.7, 455.3),
  'm_o': PoseHQ(34.0, -25.3, 302.0, 455.3),
  'm_phone': PoseHQ(77.3, -25.3, 258.7, 455.3),
  'm_phonegrin': PoseHQ(77.3, -25.3, 258.7, 455.3),
  'm_post': PoseHQ(58.7, -25.3, 277.3, 455.3),
  'm_sad': PoseHQ(128.7, -25.3, 207.3, 455.3),
  'm_shout': PoseHQ(78.7, -25.3, 257.3, 455.3),
  'm_shrug': PoseHQ(62.7, -25.3, 326.7, 455.3),
  'm_slice': PoseHQ(70.0, -25.3, 266.0, 455.3),
  'm_slicesm': PoseHQ(70.0, -25.3, 266.0, 455.3),
  'm_smug': PoseHQ(128.7, -25.3, 207.3, 455.3),
};
