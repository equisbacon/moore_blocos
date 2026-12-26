import '../modelo/bloco.dart';
import '../modelo/licao.dart';
import '../modelo/valores.dart';
import '../paginas/definicao.dart';
import 'definicao.dart';

/// Registro dos tipos de bloco: `type` do JSON → [DefinicaoDeBloco].
///
/// O app usa [RegistroDeBlocos.padrao] e pode registrar blocos próprios
/// ou trocar um existente (o último registrado vale).
class RegistroDeBlocos {
  RegistroDeBlocos();

  final Map<String, DefinicaoDeBloco> _porTipo = {};
  final Map<String, String> _apelidos = {};
  final List<DefinicaoDeBloco> _ordem = [];

  void registrar(DefinicaoDeBloco d) {
    final antigo = _porTipo[d.tipo];
    if (antigo != null) _ordem.remove(antigo);
    _porTipo[d.tipo] = d;
    _ordem.add(d);
    for (final a in d.apelidos) {
      _apelidos[a] = d.tipo;
    }
  }

  void registrarTodos(Iterable<DefinicaoDeBloco> ds) => ds.forEach(registrar);

  final Map<String, DefinicaoDePagina> _paginas = {};
  final List<DefinicaoDePagina> _ordemPaginas = [];

  /// Registra um tipo de página (o último com o mesmo `tipo` vale).
  void registrarPagina(DefinicaoDePagina d) {
    final antiga = _paginas[d.tipo];
    if (antiga != null) _ordemPaginas.remove(antiga);
    _paginas[d.tipo] = d;
    _ordemPaginas.add(d);
  }

  void registrarPaginas(Iterable<DefinicaoDePagina> ds) => ds.forEach(registrarPagina);

  /// Tipo de página; null se não existe.
  DefinicaoDePagina? pagina(String tipo) => _paginas[tipo];

  /// Tipos de página na ordem em que foram registrados.
  List<DefinicaoDePagina> get paginas => List.unmodifiable(_ordemPaginas);

  /// Definição do tipo (ou apelido); null se não existe.
  DefinicaoDeBloco? definicao(String tipo) => _porTipo[tipo] ?? _porTipo[_apelidos[tipo]];

  bool conhece(String tipo) => definicao(tipo) != null;

  /// Definições na ordem em que foram registradas.
  List<DefinicaoDeBloco> get todos => List.unmodifiable(_ordem);

  /// Grupos do catálogo na ordem de aparição.
  List<String> get grupos => {for (final d in _ordem) d.grupo}.toList();

  List<Problema> validarBloco(Bloco b, String caminho) {
    final onde = b.id.isEmpty ? caminho : '$caminho.${b.id}';
    if (b.tipo.isEmpty) return [Problema(onde, 'bloco sem type', grave: true)];
    final d = definicao(b.tipo);
    if (d == null) return [Problema(onde, 'tipo de bloco "${b.tipo}" ainda não existe no pacote')];
    final p = [...d.validar(b, onde), ..._validarTunes(b.tunes, onde)];
    var i = 0;
    for (final f in d.filhos(b)) {
      p.addAll(validarBloco(f, '$onde[${i++}]'));
    }
    return p;
  }

  List<Problema> _validarTunes(Tunes t, String onde) => [
        for (final e in Tunes.opcoes.entries)
          if (t.toJson()[e.key] case final String v when !e.value.contains(v))
            Problema('$onde.tunes.${e.key}', 'valor "$v" não existe; use ${e.value.join(' | ')}'),
        for (final k in t.extras.keys) Problema('$onde.tunes.$k', 'tune desconhecido'),
      ];

  List<Problema> validarPagina(Pagina p, String caminho) {
    final onde = p.id.isEmpty ? caminho : p.id;
    return [
      if (!Pagina.fundos.contains(p.fundo)) Problema('$onde.fundo', 'fundo "${p.fundo}" não existe; use ${Pagina.fundos.join(' | ')}'),
      if (p.revelar != 'tudo' && p.revelar != 'bloco') Problema('$onde.revelar', 'use tudo ou bloco'),
      if (p.fundo == 'cor' && p.cor == null) Problema('$onde.cor', 'fundo cor sem a cor'),
      if (p.tipo != 'conteudo' && pagina(p.tipo) == null) Problema('$onde.tipo', 'tipo de página "${p.tipo}" ainda não existe no pacote', grave: true),
      if (pagina(p.tipo) case final d?) ...d.validar(p, onde),
      for (var i = 0; i < p.blocos.length; i++) ...validarBloco(p.blocos[i], '$onde[$i]'),
      if (pagina(p.tipo) case final d?)
        for (final (i, b) in d.blocos(p).indexed) ...validarBloco(b, '$onde.dados[$i]'),
    ];
  }

  List<Problema> validarLicao(Licao l) => [
        if (l.paginas.isEmpty) const Problema('licao', 'lição sem páginas', grave: true),
        for (var i = 0; i < l.paginas.length; i++) ...validarPagina(l.paginas[i], 'p${i + 1}'),
      ];

  /// Percorre todos os blocos (com os filhos), em ordem.
  Iterable<Bloco> percorrer(Iterable<Bloco> blocos) sync* {
    for (final b in blocos) {
      yield b;
      final d = definicao(b.tipo);
      if (d != null) yield* percorrer(d.filhos(b));
    }
  }

  /// Ajuda para quem só tem o JSON.
  List<Problema> validarJson(Object? json) => validarLicao(Licao.deJson(lerMapa(json)));
}
