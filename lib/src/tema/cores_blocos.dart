import 'package:flutter/painting.dart';

/// Paleta dos blocos das lições, no claro ou no escuro.
///
/// Valores copiados das variáveis CSS do catálogo de blocos
/// (catalogo/codigo/style.css, `light-dark(claro, escuro)`).
class CoresBlocos {
  const CoresBlocos({
    required this.escuro,
    required this.fundo,
    required this.tinta,
    required this.suave,
    required this.cartao,
    required this.linha,
    this.roxo = const Color(0xFF8A53FF),
    required this.roxoTexto,
    this.amarelo = const Color(0xFFF1C24A),
    this.verde = const Color(0xFF37F583),
    required this.verdeTexto,
    this.vermelho = const Color(0xFFF04242),
    this.azul = const Color(0xFF6D9FFF),
    required this.narracao,
    required this.ok,
    required this.okBorda,
    required this.ruim,
    required this.atencao,
    required this.serie1,
    required this.serie2,
    this.fernanda = const Color(0xFFFFE4DC),
    this.matheus = const Color(0xFFFFF1B8),
    this.moore = const Color(0xFFDDFBE8),
  });

  final bool escuro;

  /// `--bg`: fundo da página.
  final Color fundo;

  /// `--ink`: texto principal.
  final Color tinta;

  /// `--soft`: texto secundário, legendas.
  final Color suave;

  /// `--card`: cartões e caixas.
  final Color cartao;

  /// `--line`: bordas e divisores.
  final Color linha;

  /// `--pur`: roxo de controle e destaque (cheio).
  final Color roxo;

  /// `--purd`: roxo para texto e linhas finas (contraste certo no tema).
  final Color roxoTexto;
  final Color amarelo, verde, verdeTexto, vermelho, azul;

  /// `--narr`: fundo lilás de narração e caixas de informação.
  final Color narracao;

  /// `--ok`, `--okb`, `--bad`: acerto (fundo e borda) e erro.
  final Color ok, okBorda, ruim;

  /// Fundo da anotação "atenção".
  final Color atencao;

  /// Cores das séries dos gráficos.
  final Color serie1, serie2;

  /// Cores dos balões de cada personagem.
  final Color fernanda, matheus, moore;

  static const claro = CoresBlocos(
    escuro: false,
    fundo: Color(0xFFFFFFF8),
    tinta: Color(0xFF222222),
    suave: Color(0xFF615B6D),
    cartao: Color(0xFFFFFFFF),
    linha: Color(0xFFE6E1F2),
    roxoTexto: Color(0xFF6B35E0),
    verdeTexto: Color(0xFF11894A),
    narracao: Color(0xFFF1EBFF),
    ok: Color(0xFFE2FBEA),
    okBorda: Color(0xFF1FB866),
    ruim: Color(0xFFFDE3E3),
    atencao: Color(0xFFFFF4D6),
    serie1: Color(0xFF8A53FF),
    serie2: Color(0xFFD9590B),
  );

  static const escuroPadrao = CoresBlocos(
    escuro: true,
    fundo: Color(0xFF222222),
    tinta: Color(0xFFFFFFF8),
    suave: Color(0xFFB9B4C4),
    cartao: Color(0xFF2D2D30),
    linha: Color(0xFF45424D),
    roxoTexto: Color(0xFFB391FF),
    verdeTexto: Color(0xFF37F583),
    narracao: Color(0xFF332B47),
    ok: Color(0xFF1F3A29),
    okBorda: Color(0xFF37F583),
    ruim: Color(0xFF4A2224),
    atencao: Color(0xFF3D3420),
    serie1: Color(0xFFA47CFF),
    serie2: Color(0xFFDE6B22),
  );

  /// Paleta para uma página de fundo [cor]: texto, caixas e bordas se
  /// ajustam ao claro ou escuro da cor (regra do fundo `cor` do catálogo).
  CoresBlocos sobreCor(Color cor) {
    final base = cor.computeLuminance() < .42 ? escuroPadrao : claro;
    final cartao = Color.lerp(cor, base.escuro ? const Color(0xFF000000) : const Color(0xFFFFFFFF), base.escuro ? .22 : .55)!;
    return base.copiar(
      fundo: cor,
      cartao: cartao,
      linha: Color.lerp(cor, base.tinta, .22)!,
      narracao: Color.lerp(cor, base.escuro ? const Color(0xFF000000) : const Color(0xFFFFFFFF), .3)!,
    );
  }

  CoresBlocos copiar({
    Color? fundo,
    Color? tinta,
    Color? suave,
    Color? cartao,
    Color? linha,
    Color? roxo,
    Color? roxoTexto,
    Color? narracao,
  }) =>
      CoresBlocos(
        escuro: escuro,
        fundo: fundo ?? this.fundo,
        tinta: tinta ?? this.tinta,
        suave: suave ?? this.suave,
        cartao: cartao ?? this.cartao,
        linha: linha ?? this.linha,
        roxo: roxo ?? this.roxo,
        roxoTexto: roxoTexto ?? this.roxoTexto,
        amarelo: amarelo,
        verde: verde,
        verdeTexto: verdeTexto,
        vermelho: vermelho,
        azul: azul,
        narracao: narracao ?? this.narracao,
        ok: ok,
        okBorda: okBorda,
        ruim: ruim,
        atencao: atencao,
        serie1: roxo ?? serie1,
        serie2: serie2,
        fernanda: fernanda,
        matheus: matheus,
        moore: moore,
      );

  /// Lê uma cor do JSON: `#RGB`, `#RRGGBB`, `#RRGGBBAA`, `rgb(...)`,
  /// `rgba(...)`, nomes em português (roxo, verde, amarelo...) e as
  /// variáveis do catálogo (`var(--pur)`). Devolve null se não entender.
  Color? ler(Object? valor) {
    if (valor is! String) return null;
    final v = valor.trim().toLowerCase();
    if (v.isEmpty) return null;
    final nomeado = _nomes[v] ?? _variaveis[v.replaceAll(' ', '')];
    if (nomeado != null) return nomeado(this);
    return lerCorCss(v);
  }

  static final Map<String, Color Function(CoresBlocos)> _nomes = {
    'roxo': (c) => c.roxo,
    'lilas': (c) => c.narracao,
    'lilás': (c) => c.narracao,
    'verde': (c) => c.verdeTexto,
    'amarelo': (c) => c.amarelo,
    'vermelho': (c) => c.vermelho,
    'azul': (c) => c.azul,
    'laranja': (c) => c.serie2,
    'rosa': (_) => const Color(0xFFD9468F),
    'preto': (_) => const Color(0xFF222222),
    'branco': (_) => const Color(0xFFFFFFF8),
    'cinza': (c) => c.suave,
    'tinta': (c) => c.tinta,
    'fundo': (c) => c.fundo,
    'fernanda': (c) => c.fernanda,
    'matheus': (c) => c.matheus,
    'moore': (c) => c.moore,
    'transparent': (_) => const Color(0x00000000),
    'transparente': (_) => const Color(0x00000000),
    'white': (_) => const Color(0xFFFFFFFF),
    'black': (_) => const Color(0xFF000000),
  };

  static final Map<String, Color Function(CoresBlocos)> _variaveis = {
    'var(--bg)': (c) => c.fundo,
    'var(--ink)': (c) => c.tinta,
    'var(--soft)': (c) => c.suave,
    'var(--card)': (c) => c.cartao,
    'var(--line)': (c) => c.linha,
    'var(--pur)': (c) => c.roxo,
    'var(--purd)': (c) => c.roxoTexto,
    'var(--yel)': (c) => c.amarelo,
    'var(--grn)': (c) => c.verde,
    'var(--grnd)': (c) => c.verdeTexto,
    'var(--red)': (c) => c.vermelho,
    'var(--blu)': (c) => c.azul,
    'var(--narr)': (c) => c.narracao,
    'var(--ok)': (c) => c.ok,
    'var(--okb)': (c) => c.okBorda,
    'var(--bad)': (c) => c.ruim,
    'var(--fer)': (c) => c.fernanda,
    'var(--mat)': (c) => c.matheus,
    'var(--moo)': (c) => c.moore,
  };
}

/// Cor CSS em hexadecimal ou rgb()/rgba(). Null se não for uma delas.
Color? lerCorCss(String v) {
  final s = v.trim().toLowerCase();
  if (s.startsWith('#')) {
    var h = s.substring(1);
    if (h.length == 3 || h.length == 4) h = h.split('').map((c) => '$c$c').join();
    if (h.length == 6) h = '${h}ff';
    if (h.length != 8) return null;
    final n = int.tryParse(h, radix: 16);
    if (n == null) return null;
    // CSS é RRGGBBAA; Color é AARRGGBB.
    return Color(((n & 0xFF) << 24) | (n >> 8));
  }
  final m = RegExp(r'^rgba?\(([^)]*)\)$').firstMatch(s);
  if (m != null) {
    final p = m[1]!.split(RegExp(r'[\s,/]+')).where((e) => e.isNotEmpty).toList();
    if (p.length < 3) return null;
    double canal(String x) => x.endsWith('%') ? (double.tryParse(x.substring(0, x.length - 1)) ?? 0) * 2.55 : double.tryParse(x) ?? 0;
    final a = p.length > 3 ? (p[3].endsWith('%') ? (double.tryParse(p[3].substring(0, p[3].length - 1)) ?? 100) / 100 : double.tryParse(p[3]) ?? 1) : 1.0;
    return Color.fromARGB((a.clamp(0, 1) * 255).round(), canal(p[0]).round().clamp(0, 255), canal(p[1]).round().clamp(0, 255), canal(p[2]).round().clamp(0, 255));
  }
  return null;
}
