import 'dart:math' as math;

/// Expressão algébrica digitada pelo aluno (`2x^2 + 3`, `3*(x/2)^2`, `2(x+1)`).
///
/// Aceita vírgula decimal, `^`, multiplicação implícita (`2x`, `2(x+1)`,
/// `(a)(b)`), π/`pi`, e as funções `sqrt`, `abs`, `sin`, `cos`, `tan`, `ln`,
/// `log` e `exp`. Quem lê devolve null quando não entende.
class Expressao {
  Expressao._(this._no);

  final _No _no;

  static Expressao? ler(String texto, {Set<String> variaveis = const {'x'}}) {
    try {
      final p = _Leitor(_tokens(texto), variaveis);
      final no = p.expressao();
      if (!p.fim) return null;
      return Expressao._(no);
    } on FormatException {
      return null;
    }
  }

  double valor(Map<String, double> v) => _no.valor(v);

  /// Duas expressões são equivalentes se dão o mesmo valor em vários pontos.
  static bool equivalentes(Expressao a, Expressao b, Set<String> variaveis) {
    const base = [-2.3, -1.0, 0.0, 0.7, 1.9, 3.4, 5.1];
    for (var i = 0; i < base.length; i++) {
      final v = <String, double>{};
      var k = 0;
      for (final nome in variaveis) {
        v[nome] = base[(i + k * 2) % base.length];
        k++;
      }
      final x = a.valor(v), y = b.valor(v);
      if (x.isNaN && y.isNaN) continue;
      if (!x.isFinite || !y.isFinite) {
        if (x == y) continue;
        return false;
      }
      if ((x - y).abs() > 1e-6 * math.max(1, y.abs())) return false;
    }
    return true;
  }
}

abstract class _No {
  double valor(Map<String, double> v);
}

class _Num extends _No {
  _Num(this.n);
  final double n;
  @override
  double valor(Map<String, double> v) => n;
}

class _Var extends _No {
  _Var(this.nome);
  final String nome;
  @override
  double valor(Map<String, double> v) => v[nome] ?? double.nan;
}

class _Bin extends _No {
  _Bin(this.op, this.a, this.b);
  final String op;
  final _No a, b;
  @override
  double valor(Map<String, double> v) {
    final x = a.valor(v), y = b.valor(v);
    return switch (op) {
      '+' => x + y,
      '-' => x - y,
      '*' => x * y,
      '/' => x / y,
      _ => math.pow(x, y).toDouble(),
    };
  }
}

class _Neg extends _No {
  _Neg(this.a);
  final _No a;
  @override
  double valor(Map<String, double> v) => -a.valor(v);
}

class _Fn extends _No {
  _Fn(this.nome, this.a);
  final String nome;
  final _No a;
  @override
  double valor(Map<String, double> v) {
    final x = a.valor(v);
    return switch (nome) {
      'sqrt' => math.sqrt(x),
      'abs' => x.abs(),
      'sin' => math.sin(x),
      'cos' => math.cos(x),
      'tan' => math.tan(x),
      'ln' => math.log(x),
      'log' => math.log(x) / math.ln10,
      _ => math.exp(x),
    };
  }
}

const _funcoes = {'sqrt', 'abs', 'sin', 'cos', 'tan', 'ln', 'log', 'exp'};

List<String> _tokens(String s) {
  final t = <String>[];
  final fonte = s.replaceAll(',', '.').replaceAll('−', '-').replaceAll('×', '*').replaceAll('·', '*').replaceAll('÷', '/').replaceAll('π', ' pi ');
  final re = RegExp(r'\s*(\d+\.?\d*|\.\d+|[A-Za-z]+|[-+*/^()])');
  var i = 0;
  while (i < fonte.length) {
    if (fonte[i].trim().isEmpty) {
      i++;
      continue;
    }
    final m = re.matchAsPrefix(fonte, i);
    if (m == null) throw const FormatException('símbolo');
    t.add(m[1]!);
    i = m.end;
  }
  return t;
}

class _Leitor {
  _Leitor(this.t, this.vars);
  final List<String> t;
  final Set<String> vars;
  var i = 0;

  bool get fim => i >= t.length;
  String? get atual => fim ? null : t[i];

  _No expressao() {
    var a = termo();
    while (atual == '+' || atual == '-') {
      final op = t[i++];
      a = _Bin(op, a, termo());
    }
    return a;
  }

  bool _comecaFator(String? s) => s != null && (RegExp(r'^[\d.A-Za-z(]').hasMatch(s));

  _No termo() {
    var a = unario();
    while (true) {
      if (atual == '*' || atual == '/') {
        final op = t[i++];
        a = _Bin(op, a, unario());
      } else if (_comecaFator(atual)) {
        a = _Bin('*', a, potencia()); // multiplicação implícita
      } else {
        return a;
      }
    }
  }

  _No unario() {
    if (atual == '-') {
      i++;
      return _Neg(unario());
    }
    if (atual == '+') {
      i++;
      return unario();
    }
    return potencia();
  }

  _No potencia() {
    final base = fator();
    if (atual == '^') {
      i++;
      return _Bin('^', base, unario());
    }
    return base;
  }

  _No fator() {
    final a = atual;
    if (a == null) throw const FormatException('fim');
    if (a == '(') {
      i++;
      final e = expressao();
      if (atual != ')') throw const FormatException('parêntese');
      i++;
      return e;
    }
    if (RegExp(r'^[\d.]').hasMatch(a)) {
      i++;
      final n = double.tryParse(a);
      if (n == null) throw const FormatException('número');
      return _Num(n);
    }
    if (RegExp(r'^[A-Za-z]+$').hasMatch(a)) {
      i++;
      final nome = a.toLowerCase();
      if (_funcoes.contains(nome)) {
        if (atual != '(') throw const FormatException('função');
        i++;
        final e = expressao();
        if (atual != ')') throw const FormatException('parêntese');
        i++;
        return _Fn(nome, e);
      }
      if (nome == 'pi') return _Num(math.pi);
      if (vars.contains(a)) return _Var(a);
      if (vars.contains(nome)) return _Var(nome);
      // "xy" sem espaço: separa em letras se todas forem variáveis.
      if (a.length > 1 && a.split('').every(vars.contains)) {
        _No r = _Var(a[0]);
        for (var k = 1; k < a.length; k++) {
          r = _Bin('*', r, _Var(a[k]));
        }
        return r;
      }
      throw const FormatException('variável');
    }
    throw const FormatException('símbolo');
  }
}
