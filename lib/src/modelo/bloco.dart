import 'valores.dart';

/// Propriedades que todo bloco aceita no campo `tunes`, sem o bloco saber.
///
/// cor, fundo, espaco, largura, alinhar, giro, sombra, opacidade, fonte e
/// traco (catálogo, rodada 3). Os valores ficam como vieram (texto) e são
/// interpretados com o tema na hora de desenhar.
class Tunes {
  const Tunes({
    this.cor,
    this.fundo,
    this.espaco,
    this.largura,
    this.alinhar,
    this.giro = 0,
    this.sombra,
    this.opacidade,
    this.fonte,
    this.traco,
    this.extras = const {},
  });

  factory Tunes.deJson(Object? json) {
    final j = lerMapa(json);
    if (j.isEmpty) return vazio;
    return Tunes(
      cor: lerTexto(j['cor']),
      fundo: lerTexto(j['fundo']),
      espaco: lerNumero(j['espaco']),
      largura: Medida.ler(j['largura']),
      alinhar: lerTexto(j['alinhar']),
      giro: lerNumero(j['giro']) ?? 0,
      sombra: lerTexto(j['sombra']),
      opacidade: lerNumero(j['opacidade']),
      fonte: lerTexto(j['fonte']),
      traco: lerTexto(j['traco']),
      extras: {
        for (final e in j.entries)
          if (!nomes.contains(e.key)) e.key: e.value,
      },
    );
  }

  static const vazio = Tunes();

  /// Nomes dos tunes conhecidos, na ordem do catálogo.
  static const nomes = ['cor', 'fundo', 'espaco', 'largura', 'alinhar', 'giro', 'sombra', 'opacidade', 'fonte', 'traco'];

  /// Valores aceitos dos tunes que são escolha.
  static const opcoes = {
    'alinhar': ['esquerda', 'centro', 'direita'],
    'sombra': ['suave', 'dura', 'colada'],
    'fonte': ['padrao', 'sistema', 'mono', 'mao', 'caneta', 'fala', 'serifa', 'titulo'],
    'traco': ['mao', 'limpo'],
  };

  final String? cor;
  final String? fundo;

  /// Margem acima e abaixo, em px.
  final double? espaco;
  final Medida? largura;

  /// `centro` ou `direita` (também alinha o texto do bloco).
  final String? alinhar;

  /// Graus, sentido horário.
  final double giro;
  final String? sombra;
  final double? opacidade;
  final String? fonte;

  /// `mao` força o traço de mão; `limpo` desliga. Sem valor, segue o tema.
  final String? traco;

  /// Tunes que este pacote ainda não conhece (preservados no toJson).
  final Map<String, Object?> extras;

  bool get vazios =>
      cor == null &&
      fundo == null &&
      espaco == null &&
      largura == null &&
      alinhar == null &&
      giro == 0 &&
      sombra == null &&
      opacidade == null &&
      fonte == null &&
      traco == null;

  Map<String, Object?> toJson() => {
        'cor': ?cor,
        'fundo': ?fundo,
        'espaco': ?espaco,
        'largura': ?largura?.toString(),
        'alinhar': ?alinhar,
        if (giro != 0) 'giro': giro,
        'sombra': ?sombra,
        'opacidade': ?opacidade,
        'fonte': ?fonte,
        'traco': ?traco,
        ...extras,
      };
}

/// Um bloco no formato do editor.js: `{id, type, data, tunes}`.
class Bloco {
  const Bloco({this.id = '', required this.tipo, this.dados = const {}, this.tunes = Tunes.vazio, this.json});

  factory Bloco.deJson(Object? json) {
    final j = lerMapa(json);
    final dados = lerMapa(j['data'] ?? j['dados']);
    var tunes = Tunes.deJson(j['tunes']);
    // `traco` também vale como parâmetro do bloco (data.traco), em qualquer
    // tipo; o tune, quando existe, tem prioridade.
    final tracoDoBloco = lerTexto(dados['traco']);
    if (tunes.traco == null && (tracoDoBloco == 'mao' || tracoDoBloco == 'limpo')) {
      tunes = Tunes.deJson({...tunes.toJson(), 'traco': tracoDoBloco});
    }
    return Bloco(
      id: lerTexto(j['id']) ?? '',
      tipo: lerTexto(j['type'] ?? j['tipo']) ?? '',
      dados: dados,
      tunes: tunes,
      json: j,
    );
  }

  final String id;

  /// Campo `type` do JSON.
  final String tipo;

  /// Campo `data` do JSON: os parâmetros do bloco.
  final Map<String, Object?> dados;
  final Tunes tunes;

  /// JSON original (o bloco `interativo` passa ele inteiro para o motor).
  final Map<String, Object?>? json;

  Object? operator [](String nome) => dados[nome];

  /// Lista de blocos filhos guardada em [campo] (ex.: `blocos` do container).
  List<Bloco> filhos(String campo) => [for (final b in lerLista(dados[campo])) if (b is Map) Bloco.deJson(b)];

  Map<String, Object?> toJson() => {
        if (id.isNotEmpty) 'id': id,
        'type': tipo,
        'data': dados,
        if (!tunes.vazios || tunes.extras.isNotEmpty) 'tunes': tunes.toJson(),
      };

  @override
  String toString() => 'Bloco($tipo${id.isEmpty ? '' : ' #$id'})';
}
