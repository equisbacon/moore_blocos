import 'dart:math' as math;

/// Formata como o navegador em pt-BR: vírgula decimal e ponto de milhar.
///
/// Sem [casas], mostra até [maxCasas] e tira os zeros do fim.
String formatarNumero(num v, {int? casas, int maxCasas = 2, bool milhar = true}) {
  if (v.isNaN || v.isInfinite) return '$v';
  var s = v.toDouble().toStringAsFixed(casas ?? maxCasas);
  if (casas == null && s.contains('.')) {
    s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  }
  if (s == '-0') s = '0';
  final partes = s.split('.');
  var inteira = partes[0];
  final neg = inteira.startsWith('-');
  if (neg) inteira = inteira.substring(1);
  if (milhar && inteira.length > 3) {
    final b = StringBuffer();
    for (var i = 0; i < inteira.length; i++) {
      if (i > 0 && (inteira.length - i) % 3 == 0) b.write('.');
      b.write(inteira[i]);
    }
    inteira = b.toString();
  }
  return '${neg ? '-' : ''}$inteira${partes.length > 1 ? ',${partes[1]}' : ''}';
}

/// Casas decimais de [v] (no máximo [max]).
int casasDe(num v, [int max = 2]) {
  for (var i = 0; i < max; i++) {
    final f = v * math.pow(10, i);
    if ((f - f.roundToDouble()).abs() < 1e-9) return i;
  }
  return max;
}
