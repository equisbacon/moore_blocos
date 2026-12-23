import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show pacoteMotor;

/// Expressões que existem em PNG no moore_motor (assets/personagens).
const expressoesMoore = ['feliz', 'desconfiado', 'surpreso', 'dormindo', 'bravo', 'planejando', 'preocupado', 'tedio', 'fome'];
const expressoesHumanos = ['normal', 'feliz', 'rindo', 'surpresa', 'pensando', 'preocupada', 'desconfiada', 'brava', 'entediada', 'envergonhada'];

/// Nomes antigos do catálogo (`moo`, `mooDes`...) para a expressão.
const _apelidos = {
  'moo': 'feliz',
  'moodes': 'desconfiado',
  'mooalert': 'surpreso',
  'moosurp': 'surpreso',
  'moosleep': 'dormindo',
  'moozz': 'dormindo',
  'moosent': 'feliz',
  'moobravo': 'bravo',
  'mooplan': 'planejando',
  'moopreo': 'preocupado',
  'mootedio': 'tedio',
  'moofome': 'fome',
  // Quadros do exemplo de animação do catálogo (Moore mudando de expressão).
  'moof0': 'feliz',
  'moof1': 'surpreso',
  'moof2': 'desconfiado',
  'moof3': 'planejando',
};

/// Caminho do PNG de [quem] com [expressao]; null se não houver.
String? arquivoDoPersonagem(String quem, String? expressao) {
  final q = quem.toLowerCase();
  var e = (expressao ?? '').toLowerCase().replaceFirst('$q-', '');
  e = _apelidos[e] ?? e;
  if (q == 'moore') {
    if (!expressoesMoore.contains(e)) e = 'feliz';
  } else if (q == 'fernanda' || q == 'matheus') {
    // Os arquivos usam a forma feminina para os dois (matheus-brava.png).
    e = e.replaceFirst(RegExp(r'o$'), 'a');
    if (!expressoesHumanos.contains(e)) e = 'normal';
  } else {
    return null;
  }
  return 'assets/personagens/$q-$e.png';
}

/// Rosto/corpo do personagem a partir dos PNGs do motor.
class ImagemDoPersonagem extends StatelessWidget {
  const ImagemDoPersonagem({super.key, required this.quem, this.expressao, this.largura = 70});
  final String quem;
  final String? expressao;
  final double largura;

  @override
  Widget build(BuildContext context) {
    final a = arquivoDoPersonagem(quem, expressao);
    if (a == null) return SizedBox(width: largura, height: largura);
    return Image.asset(a, package: pacoteMotor, width: largura, fit: BoxFit.contain, semanticLabel: '$quem ${expressao ?? ''}'.trim());
  }
}

/// Cor de destaque de cada personagem (balões, nomes em transcrições).
Color corDoPersonagem(String quem, Color padrao) => switch (quem.toLowerCase()) {
      'fernanda' => const Color(0xFFD9577A),
      'matheus' => const Color(0xFFC79200),
      'moore' => const Color(0xFF2E9E62),
      _ => padrao,
    };
