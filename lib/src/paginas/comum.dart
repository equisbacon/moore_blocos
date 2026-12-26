import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../blocos/quadrinhos/poses.dart';
import '../blocos/redes/pessoas.dart';
import '../comum/ilustracoes.dart';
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

/// Desenho de apoio de uma página (`svg: "tri"`, `svg: ["pizza", 8, 160]`
/// ou o id de uma imagem do app).
Widget figuraDoCatalogo(BuildContext context, Object? spec, {String? alt}) => imagemOuIlustracao(context, spec, alt: alt);

/// Caixinha de marcar das páginas de objeto (manual, receita): quadrada,
/// com o visto desenhado. Controle, então sem traço de mão.
class CaixaDeMarcar extends StatelessWidget {
  const CaixaDeMarcar({super.key, required this.marcada, required this.cor, this.fundo = const Color(0xFFFFFFFF), this.tamanho = 22});
  final bool marcada;
  final Color cor, fundo;
  final double tamanho;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        width: tamanho,
        height: tamanho,
        decoration: BoxDecoration(
          color: marcada ? cor : fundo,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: cor, width: 2),
        ),
        child: marcada ? CustomPaint(painter: _Visto()) : null,
      );
}

class _Visto extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = const Color(0xFFFFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(
      Path()
        ..moveTo(size.width * .22, size.height * .52)
        ..lineTo(size.width * .43, size.height * .72)
        ..lineTo(size.width * .78, size.height * .3),
      p,
    );
  }

  @override
  bool shouldRepaint(_Visto o) => false;
}

/// Lupa desenhada (barra de busca do verbete e da página de busca).
class Lupa extends StatelessWidget {
  const Lupa({super.key, required this.cor, this.tamanho = 18});
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) => SizedBox(width: tamanho, height: tamanho, child: CustomPaint(painter: _PintorDaLupa(cor)));
}

class _PintorDaLupa extends CustomPainter {
  _PintorDaLupa(this.cor);
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .11
      ..strokeCap = StrokeCap.round;
    final r = size.width * .32;
    canvas.drawCircle(Offset(size.width * .42, size.height * .42), r, p);
    canvas.drawLine(Offset(size.width * .66, size.height * .66), Offset(size.width * .9, size.height * .9), p);
  }

  @override
  bool shouldRepaint(_PintorDaLupa o) => o.cor != cor;
}

/// Disco com "!" (aviso de atenção do manual).
class SinalDeAtencao extends StatelessWidget {
  const SinalDeAtencao({super.key, this.cor = const Color(0xFF222222), this.tamanho = 20});
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: tamanho,
        height: tamanho,
        child: CustomPaint(painter: _PintorDoAlerta(cor)),
      );
}

class _PintorDoAlerta extends CustomPainter {
  _PintorDoAlerta(this.cor);
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final tri = Path()
      ..moveTo(w / 2, w * .06)
      ..lineTo(w * .96, w * .92)
      ..lineTo(w * .04, w * .92)
      ..close();
    canvas.drawPath(tri, Paint()..color = cor..style = PaintingStyle.stroke..strokeWidth = w * .1..strokeJoin = StrokeJoin.round);
    final p = Paint()..color = cor..style = PaintingStyle.stroke..strokeWidth = w * .1..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(w / 2, w * .38), Offset(w / 2, w * .62), p);
    canvas.drawCircle(Offset(w / 2, w * .76), w * .045, Paint()..color = cor);
  }

  @override
  bool shouldRepaint(_PintorDoAlerta o) => o.cor != cor;
}

/// Relógio simples (tempo da receita).
class RelogioDesenhado extends StatelessWidget {
  const RelogioDesenhado({super.key, required this.cor, this.tamanho = 15});
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) => SizedBox(width: tamanho, height: tamanho, child: CustomPaint(painter: _PintorDoRelogio(cor)));
}

class _PintorDoRelogio extends CustomPainter {
  _PintorDoRelogio(this.cor);
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final p = Paint()
      ..color = cor
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * .1
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(Offset(w / 2, w / 2), w * .42, p);
    canvas.drawLine(Offset(w / 2, w / 2), Offset(w / 2, w * .24), p);
    canvas.drawLine(Offset(w / 2, w / 2), Offset(w * .7, w * .6), p);
  }

  @override
  bool shouldRepaint(_PintorDoRelogio o) => o.cor != cor;
}

/// Alternativas "a)", "b)"... como no papel.
String letraDaAlternativa(int i) => '${String.fromCharCode(97 + i)})';
