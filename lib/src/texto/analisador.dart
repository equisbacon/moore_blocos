/// Leitor do texto rico das lições: HTML restrito + `$latex$` + `{{variavel}}`.
///
/// Tags aceitas: b, strong, i, em, u, s, del, mark (data-cor), span
/// (data-tip, data-estilo mao|riscado, data-fala, data-cor), a (data-wiki),
/// code, kbd, sub, sup, small, br. Outras tags são ignoradas (o texto de
/// dentro fica). `\$` escreve um cifrão (R\$ 30).
library;

sealed class NoTexto {
  const NoTexto();

  /// Quantos caracteres "contam" para dividir o texto (fórmula e variável
  /// valem 1, não se partem).
  int get tamanho;
}

class NoPalavras extends NoTexto {
  const NoPalavras(this.texto);
  final String texto;
  @override
  int get tamanho => texto.length;
  @override
  String toString() => 'Palavras("$texto")';
}

class NoTag extends NoTexto {
  const NoTag(this.nome, this.atributos, this.filhos);
  final String nome;
  final Map<String, String> atributos;
  final List<NoTexto> filhos;
  @override
  int get tamanho => filhos.fold(0, (s, f) => s + f.tamanho);
  NoTag com(List<NoTexto> f) => NoTag(nome, atributos, f);
  @override
  String toString() => 'Tag($nome $atributos $filhos)';
}

class NoFormula extends NoTexto {
  const NoFormula(this.tex);
  final String tex;
  @override
  int get tamanho => 1;
  @override
  String toString() => 'Formula($tex)';
}

class NoVariavel extends NoTexto {
  const NoVariavel(this.nome);
  final String nome;
  @override
  int get tamanho => 1;
  @override
  String toString() => 'Variavel($nome)';
}

class NoQuebra extends NoTexto {
  const NoQuebra();
  @override
  int get tamanho => 1;
}

const _vazias = {'br', 'hr', 'img', 'wbr'};
final _tag = RegExp(r'''^<\s*(/)?\s*([a-zA-Z][a-zA-Z0-9]*)((?:\s+[a-zA-Z_:][-a-zA-Z0-9_:.]*(?:\s*=\s*(?:"[^"]*"|'[^']*'|[^\s"'>]+))?)*)\s*(/)?\s*>''');
final _atributo = RegExp(r'''([a-zA-Z_:][-a-zA-Z0-9_:.]*)(?:\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s"'>]+)))?''');
final _entidade = RegExp(r'^&(#x[0-9a-fA-F]+|#[0-9]+|[a-zA-Z]+);');
const _entidades = {'amp': '&', 'lt': '<', 'gt': '>', 'quot': '"', 'apos': "'", 'nbsp': '\u00A0', 'mdash': '\u2014', 'ndash': '\u2013', 'hellip': '\u2026', 'times': '\u00D7', 'middot': '\u00B7', 'deg': '\u00B0', 'pi': '\u03C0'};

/// Analisa o texto. Nunca falha: o que não entende vira texto.
List<NoTexto> analisarTexto(String? fonte) {
  if (fonte == null || fonte.isEmpty) return const [];
  final raiz = <NoTexto>[];
  final pilha = <(String, Map<String, String>, List<NoTexto>)>[];
  List<NoTexto> atual() => pilha.isEmpty ? raiz : pilha.last.$3;
  final buf = StringBuffer();
  void soltar() {
    if (buf.isEmpty) return;
    atual().add(NoPalavras(buf.toString()));
    buf.clear();
  }

  var i = 0;
  final s = fonte;
  while (i < s.length) {
    final c = s[i];
    if (c == r'\' && i + 1 < s.length && s[i + 1] == r'$') {
      buf.write(r'$');
      i += 2;
      continue;
    }
    if (c == r'$') {
      final fim = _fimDaFormula(s, i + 1);
      if (fim > i + 1) {
        soltar();
        atual().add(NoFormula(s.substring(i + 1, fim)));
        i = fim + 1;
        continue;
      }
    }
    if (c == '{' && s.startsWith('{{', i)) {
      final fim = s.indexOf('}}', i + 2);
      if (fim > i + 2) {
        final nome = s.substring(i + 2, fim).trim();
        if (RegExp(r'^[\w.\-]+$').hasMatch(nome)) {
          soltar();
          atual().add(NoVariavel(nome));
          i = fim + 2;
          continue;
        }
      }
    }
    if (c == '<') {
      final m = _tag.firstMatch(s.substring(i));
      if (m != null) {
        soltar();
        final fecha = m[1] != null;
        final nome = m[2]!.toLowerCase();
        if (fecha) {
          final pos = pilha.lastIndexWhere((e) => e.$1 == nome);
          if (pos >= 0) {
            while (pilha.length > pos) {
              final (n, a, f) = pilha.removeLast();
              atual().add(NoTag(n, a, f));
            }
          }
        } else if (_vazias.contains(nome) || m[4] != null) {
          atual().add(nome == 'br' ? const NoQuebra() : NoTag(nome, _lerAtributos(m[3] ?? ''), const []));
        } else {
          pilha.add((nome, _lerAtributos(m[3] ?? ''), <NoTexto>[]));
        }
        i += m[0]!.length;
        continue;
      }
    }
    if (c == '&') {
      final m = _entidade.firstMatch(s.substring(i, (i + 12).clamp(0, s.length)));
      if (m != null) {
        final e = m[1]!;
        String? t;
        if (e.startsWith('#x')) {
          t = String.fromCharCode(int.parse(e.substring(2), radix: 16));
        } else if (e.startsWith('#')) {
          t = String.fromCharCode(int.parse(e.substring(1)));
        } else {
          t = _entidades[e];
        }
        if (t != null) {
          buf.write(t);
          i += m[0]!.length;
          continue;
        }
      }
    }
    buf.write(c);
    i++;
  }
  soltar();
  while (pilha.isNotEmpty) {
    final (n, a, f) = pilha.removeLast();
    atual().add(NoTag(n, a, f));
  }
  return raiz;
}

int _fimDaFormula(String s, int de) {
  for (var j = de; j < s.length; j++) {
    if (s[j] == r'\') {
      j++;
      continue;
    }
    if (s[j] == r'$') return j;
    if (s[j] == '\n') return -1;
  }
  return -1;
}

Map<String, String> _lerAtributos(String s) => {
      for (final m in _atributo.allMatches(s)) m[1]!.toLowerCase(): m[2] ?? m[3] ?? m[4] ?? '',
    };

/// Texto puro (sem tags), com fórmulas como estão e variáveis como `…`.
String textoPuro(List<NoTexto> nos) {
  final b = StringBuffer();
  void ir(List<NoTexto> l) {
    for (final n in l) {
      switch (n) {
        case NoPalavras(:final texto):
          b.write(texto);
        case NoTag(:final filhos):
          ir(filhos);
        case NoFormula(:final tex):
          b.write(tex);
        case NoVariavel():
          b.write('…');
        case NoQuebra():
          b.write('\n');
      }
    }
  }

  ir(nos);
  return b.toString();
}

/// Divide [nos] depois de [n] unidades de [NoTexto.tamanho], mantendo as
/// tags abertas dos dois lados (para a capitular).
(List<NoTexto>, List<NoTexto>) dividirTexto(List<NoTexto> nos, int n) {
  final antes = <NoTexto>[], depois = <NoTexto>[];
  var resto = n;
  for (final no in nos) {
    if (resto <= 0) {
      depois.add(no);
      continue;
    }
    final t = no.tamanho;
    if (t <= resto) {
      antes.add(no);
      resto -= t;
      continue;
    }
    switch (no) {
      case NoPalavras(:final texto):
        antes.add(NoPalavras(texto.substring(0, resto)));
        depois.add(NoPalavras(texto.substring(resto)));
      case NoTag(:final filhos):
        final (a, d) = dividirTexto(filhos, resto);
        antes.add(no.com(a));
        depois.add(no.com(d));
      default:
        depois.add(no);
    }
    resto = 0;
  }
  return (antes, depois);
}

/// Variáveis citadas no texto.
Set<String> variaveisDe(List<NoTexto> nos) => {
      for (final n in nos)
        ...switch (n) {
          NoVariavel(:final nome) => {nome},
          NoTag(:final filhos) => variaveisDe(filhos),
          _ => const <String>{},
        },
    };

/// Tags que o texto usa e o pacote não conhece (para o validador).
Set<String> tagsDesconhecidas(List<NoTexto> nos) => {
      for (final n in nos)
        if (n is NoTag) ...{
          if (!tagsConhecidas.contains(n.nome)) n.nome,
          ...tagsDesconhecidas(n.filhos),
        },
    };

const tagsConhecidas = {'b', 'strong', 'i', 'em', 'u', 's', 'del', 'strike', 'mark', 'span', 'a', 'code', 'kbd', 'sub', 'sup', 'small', 'br', 'p', 'big'};

/// Número no jeito brasileiro: vírgula decimal, sem zeros sobrando.
String formatarNumero(num v, {int casas = 2}) {
  if (v is int || v == v.roundToDouble()) {
    return _milhar(v.round().toString());
  }
  var s = v.toStringAsFixed(casas);
  s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  final partes = s.split('.');
  return partes.length == 1 ? _milhar(partes[0]) : '${_milhar(partes[0])},${partes[1]}';
}

String _milhar(String inteiro) {
  final neg = inteiro.startsWith('-');
  final d = neg ? inteiro.substring(1) : inteiro;
  if (d.length <= 4) return inteiro;
  final b = StringBuffer();
  for (var i = 0; i < d.length; i++) {
    if (i > 0 && (d.length - i) % 3 == 0) b.write('.');
    b.write(d[i]);
  }
  return '${neg ? '-' : ''}$b';
}
