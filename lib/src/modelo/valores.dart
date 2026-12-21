/// Leitura tolerante dos valores do JSON das lições.
///
/// O JSON vem de autores (e de geradores), então número pode chegar como
/// texto, booleano como "true" e lista como item solto. Estas funções
/// aceitam o que der para entender e devolvem o padrão no resto.
library;

double? lerNumero(Object? v) {
  if (v is num) return v.toDouble();
  if (v is String) return double.tryParse(v.trim().replaceAll(',', '.').replaceAll(RegExp(r'(px|deg|°)$'), ''));
  return null;
}

int? lerInteiro(Object? v) => lerNumero(v)?.round();

bool lerBool(Object? v, [bool padrao = false]) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  if (v is String) {
    final s = v.trim().toLowerCase();
    if (s == 'true' || s == 'sim' || s == '1') return true;
    if (s == 'false' || s == 'nao' || s == 'não' || s == '0') return false;
  }
  return padrao;
}

String? lerTexto(Object? v) {
  if (v == null) return null;
  if (v is String) return v;
  if (v is num || v is bool) return '$v';
  return null;
}

List<Object?> lerLista(Object? v) {
  if (v is List) return v;
  if (v == null) return const [];
  return [v];
}

Map<String, Object?> lerMapa(Object? v) => v is Map ? v.cast<String, Object?>() : const {};

/// Medida CSS simples: `240`, `"240px"`, `"70%"`.
class Medida {
  const Medida.px(this.valor) : porcento = false;
  const Medida.porcento(this.valor) : porcento = true;

  final double valor;
  final bool porcento;

  static Medida? ler(Object? v) {
    if (v is num) return Medida.px(v.toDouble());
    if (v is! String) return null;
    final s = v.trim().toLowerCase();
    if (s.endsWith('%')) {
      final n = double.tryParse(s.substring(0, s.length - 1));
      return n == null ? null : Medida.porcento(n);
    }
    final n = double.tryParse(s.replaceAll('px', '').trim());
    return n == null ? null : Medida.px(n);
  }

  /// Valor em px dentro de uma largura disponível [total].
  double emPx(double total) => porcento ? total * valor / 100 : valor;

  @override
  String toString() => porcento ? '$valor%' : '${valor}px';
}
