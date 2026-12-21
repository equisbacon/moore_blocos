import 'package:flutter/widgets.dart';

/// Patinha do Moore (almofada e quatro dedos), para listas e divisores.
class Patinha extends StatelessWidget {
  const Patinha({super.key, required this.cor, this.tamanho = 20});
  final Color cor;
  final double tamanho;

  @override
  Widget build(BuildContext context) => CustomPaint(size: Size.square(tamanho), painter: _PintaPata(cor));
}

class _PintaPata extends CustomPainter {
  _PintaPata(this.cor);
  final Color cor;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 20;
    final p = Paint()..color = cor;
    // Almofada grande: três lóbulos embaixo.
    final almofada = Path()
      ..moveTo(10 * s, 9.6 * s)
      ..cubicTo(13.6 * s, 9.6 * s, 16.4 * s, 13.4 * s, 16 * s, 15.8 * s)
      ..cubicTo(15.6 * s, 18.4 * s, 12.6 * s, 17.4 * s, 10 * s, 17.4 * s)
      ..cubicTo(7.4 * s, 17.4 * s, 4.4 * s, 18.4 * s, 4 * s, 15.8 * s)
      ..cubicTo(3.6 * s, 13.4 * s, 6.4 * s, 9.6 * s, 10 * s, 9.6 * s)
      ..close();
    canvas.drawPath(almofada, p);
    for (final (x, y, r) in [(3.2, 8.4, 2.1), (7.2, 4.4, 2.3), (12.8, 4.4, 2.3), (16.8, 8.4, 2.1)]) {
      canvas.drawOval(Rect.fromCenter(center: Offset(x * s, y * s), width: r * 2 * s, height: r * 2.5 * s), p);
    }
  }

  @override
  bool shouldRepaint(_PintaPata o) => o.cor != cor;
}
