import 'dart:async';

import 'package:flutter/foundation.dart';

/// Relógio de um vídeo ou áudio simulado (sem arquivo de mídia): conta o
/// tempo, aceita pausa, busca e velocidade.
class ReprodutorSimulado extends ChangeNotifier {
  ReprodutorSimulado({required this.duracao, this.aoAvancar});

  final double duracao;

  /// Chamado a cada passo com o tempo novo; devolva true para pausar.
  final bool Function(double t)? aoAvancar;
  double t = 0;
  double velocidade = 1;
  bool tocando = false;
  Timer? _timer;

  bool get terminou => t >= duracao;

  void tocar() {
    if (duracao <= 0) return;
    if (terminou) t = 0;
    tocando = true;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 100), (_) => _passo());
    notifyListeners();
  }

  void pausar() {
    tocando = false;
    _timer?.cancel();
    _timer = null;
    notifyListeners();
  }

  void alternar() => tocando ? pausar() : tocar();

  void buscar(double novo) {
    t = novo.clamp(0, duracao).toDouble();
    notifyListeners();
  }

  void mudarVelocidade(double v) {
    velocidade = v;
    notifyListeners();
  }

  void _passo() {
    t = (t + .1 * velocidade).clamp(0, duracao).toDouble();
    if (t >= duracao) {
      pausar();
      return;
    }
    if (aoAvancar?.call(t) ?? false) {
      pausar();
      return;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

String formatarTempo(double s) {
  final i = s.floor();
  return '${i ~/ 60}:${(i % 60).toString().padLeft(2, '0')}';
}
