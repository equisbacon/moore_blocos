import 'bloco.dart';
import 'valores.dart';

/// Uma página da lição: tipo, fundo, como revelar e os blocos.
class Pagina {
  const Pagina({
    this.id = '',
    this.tipo = 'conteudo',
    this.fundo = 'padrao',
    this.cor,
    this.revelar = 'tudo',
    this.traco,
    this.fonte,
    this.blocos = const [],
    this.dados = const {},
  });

  factory Pagina.deJson(Object? json) {
    final j = lerMapa(json);
    return Pagina(
      id: lerTexto(j['id']) ?? '',
      tipo: lerTexto(j['tipo'] ?? j['type']) ?? 'conteudo',
      fundo: lerTexto(j['fundo']) ?? 'padrao',
      cor: lerTexto(j['cor']),
      revelar: lerTexto(j['revelar']) ?? 'tudo',
      traco: lerTexto(j['traco']),
      fonte: lerTexto(j['fonte']),
      blocos: [for (final b in lerLista(j['blocos'])) if (b is Map) Bloco.deJson(b)],
      dados: {
        for (final e in j.entries)
          if (!_campos.contains(e.key)) e.key: e.value,
      },
    );
  }

  static const _campos = {'id', 'tipo', 'type', 'fundo', 'cor', 'revelar', 'traco', 'fonte', 'blocos'};

  /// Fundos do catálogo.
  static const fundos = ['padrao', 'cor', 'pontilhado', 'quadriculado', 'pautado', 'papel', 'quadro', 'planta'];

  final String id;
  final String tipo;
  final String fundo;

  /// Cor do fundo `cor` (css).
  final String? cor;

  /// `tudo` (padrão, entra em cascata) ou `bloco` (um por vez).
  final String revelar;
  final String? traco;
  final String? fonte;
  final List<Bloco> blocos;

  /// Campos próprios do tipo de página (jornal, carta, livro...).
  final Map<String, Object?> dados;

  Map<String, Object?> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'tipo': tipo,
        'fundo': fundo,
        'cor': ?cor,
        'revelar': revelar,
        'traco': ?traco,
        'fonte': ?fonte,
        ...dados,
        'blocos': [for (final b in blocos) b.toJson()],
      };
}

/// Uma lição inteira. Aceita o envelope `{versao, licao: {...}}` da
/// lição da pizza ou a lição direto.
class Licao {
  const Licao({required this.id, this.titulo = '', this.paginas = const [], this.versaoFormato, this.dados = const {}});

  factory Licao.deJson(Object? json) {
    var j = lerMapa(json);
    final versao = lerTexto(j['versao']);
    if (j['licao'] is Map) j = lerMapa(j['licao']);
    return Licao(
      id: lerTexto(j['id']) ?? '',
      titulo: lerTexto(j['titulo']) ?? '',
      versaoFormato: versao,
      paginas: [for (final p in lerLista(j['paginas'])) if (p is Map) Pagina.deJson(p)],
      dados: {
        for (final e in j.entries)
          if (e.key != 'id' && e.key != 'titulo' && e.key != 'paginas') e.key: e.value,
      },
    );
  }

  final String id;
  final String titulo;
  final String? versaoFormato;
  final List<Pagina> paginas;

  /// Curso, módulo, níveis, personagens, wiki, motor, estilo...
  final Map<String, Object?> dados;

  Map<String, Object?> toJson() {
    final l = {'id': id, 'titulo': titulo, ...dados, 'paginas': [for (final p in paginas) p.toJson()]};
    return versaoFormato == null ? l : {'versao': versaoFormato, 'licao': l};
  }
}
