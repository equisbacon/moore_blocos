import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:moore_blocos/moore_blocos.dart';

/// Aba Blocos: escolhe um bloco e vê os exemplos do catálogo ao vivo.
class PaginaBlocos extends StatefulWidget {
  const PaginaBlocos({super.key, required this.registro, required this.catalogo});
  final RegistroDeBlocos registro;
  final Map<String, Object?> catalogo;

  @override
  State<PaginaBlocos> createState() => _PaginaBlocosState();
}

class _PaginaBlocosState extends State<PaginaBlocos> {
  String tipo = 'paragrafo';
  final Set<int> jsonAberto = {};

  @override
  void initState() {
    super.initState();
    final q = Uri.base.queryParameters['bloco'];
    if (q != null && widget.registro.conhece(q)) tipo = widget.registro.definicao(q)!.tipo;
  }

  List<Map<String, Object?>> get _exemplos {
    for (final b in (widget.catalogo['blocos'] as List).cast<Map>()) {
      if (b['tipo'] == tipo) {
        return [
          for (final e in (b['exemplos'] as List).cast<Map>()) e.cast<String, Object?>(),
          ...?_exemplosAlemDoCatalogo[tipo],
        ];
      }
    }
    if (tipo == 'pergunta') {
      // Os exemplos de pergunta ficam na lista de modos do catálogo; só entram os que já existem.
      final prontos = modosDePergunta.keys.toSet();
      return [
        for (final q in (widget.catalogo['perguntas'] as List).cast<Map>())
          if (prontos.contains(((q['exemplo'] as Map)['data'] as Map)['modo']))
            {'rotulo': '${q['nome']}', 'bloco': (q['exemplo'] as Map).cast<String, Object?>()},
      ];
    }
    return _exemplosExtras[tipo] ?? const [];
  }

  /// Exemplos a mais para a vitrine (variações que o catálogo HTML não mostrava).
  static final _exemplosAlemDoCatalogo = <String, List<Map<String, Object?>>>{
    'biografia': [
      for (final (r, nome, foto) in [('comum', 'Moore', 'moore-dormindo'), ('rara', 'Fernanda', 'fernanda-feliz'), ('epica', 'Matheus', 'matheus-rindo'), ('lendaria', 'Moore, o gato', 'moore-feliz')])
        {
          'rotulo': 'Carta $r com foto',
          'bloco': {
            'id': 'carta-$r',
            'type': 'biografia',
            'data': {
              'estilo': 'carta',
              'nome': nome,
              'foto': foto,
              'datas': 'personagem',
              'raridade': r,
              'texto': 'Efeito: quando alguém erra a conta, esta carta oferece uma dica.',
              'atributos': [['Curiosidade', 90], ['Preguiça', 60], ['Fome', 100]],
            },
          },
        },
    ],
  };

  /// Exemplos que o catálogo HTML não tinha (o interativo era "simulação").
  static final _exemplosExtras = <String, List<Map<String, Object?>>>{
    'interativo': [
      {
        'rotulo': 'Polígonos de Arquimedes (rascunho, padrão)',
        'bloco': {'id': 'int-1', 'type': 'interativo', 'data': {'componente': 'moore/poligonos-arquimedes', 'versao': '^1', 'pergunta': 'Aumente os lados. O que acontece com o perímetro?'}},
      },
      {
        'rotulo': 'Área na grade',
        'bloco': {'id': 'int-2', 'type': 'interativo', 'data': {'componente': 'moore/area-na-grade', 'versao': '^1'}},
      },
    ],
  };

  @override
  Widget build(BuildContext context) {
    final cores = TemaBlocos.coresDe(context);
    final defs = widget.registro.todos;
    final d = widget.registro.definicao(tipo)!;
    final exemplos = _exemplos;
    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 40),
      children: [
        SizedBox(
          height: 52,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final x in defs)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(x.nome),
                    selected: x.tipo == tipo,
                    onSelected: (_) => setState(() {
                      tipo = x.tipo;
                      jsonAberto.clear();
                    }),
                  ),
                ),
            ],
          ),
        ),
        Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                const SizedBox(height: 12),
                Text('${d.grupo} · ${d.tipo}', style: FonteBloco.titulo.estilo(tamanho: 14, cor: cores.roxoTexto, peso: FontWeight.w700)),
                Text(d.nome, style: FonteBloco.titulo.estilo(tamanho: 28, cor: cores.tinta, peso: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(d.descricao, style: FonteBloco.leitura.estilo(tamanho: 15, cor: cores.suave)),
                const SizedBox(height: 12),
                _TabelaDeParametros(d: d),
                for (var i = 0; i < exemplos.length; i++) _exemplo(context, cores, i, exemplos[i]),
              ]),
            ),
          ),
        ),
      ],
    );
  }

  Widget _exemplo(BuildContext context, CoresBlocos cores, int i, Map<String, Object?> e) {
    final json = (e['bloco'] as Map).cast<String, Object?>();
    final b = Bloco.deJson(json);
    final problemas = widget.registro.validarBloco(b, b.id);
    return Padding(
      padding: const EdgeInsets.only(top: 22),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Expanded(child: Text(e['rotulo'] as String, style: FonteBloco.titulo.estilo(tamanho: 16, cor: cores.suave, peso: FontWeight.w700))),
          TextButton(
            onPressed: () => setState(() => jsonAberto.contains(i) ? jsonAberto.remove(i) : jsonAberto.add(i)),
            child: Text(jsonAberto.contains(i) ? 'esconder JSON' : 'JSON'),
          ),
        ]),
        const SizedBox(height: 6),
        DecoratedBox(
          decoration: BoxDecoration(border: Border.all(color: cores.linha), borderRadius: BorderRadius.circular(16)),
          child: FundoDaPagina(
            child: Padding(padding: const EdgeInsets.all(16), child: BlocoView(b, key: ValueKey('${b.id}/$tipo/$i'))),
          ),
        ),
        for (final p in problemas)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text('• $p', style: FonteBloco.mono.estilo(tamanho: 12, cor: p.grave ? cores.vermelho : cores.suave)),
          ),
        if (jsonAberto.contains(i))
          Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: cores.cartao, borderRadius: BorderRadius.circular(12), border: Border.all(color: cores.linha)),
            child: SelectableText(const JsonEncoder.withIndent('  ').convert(json), style: FonteBloco.mono.estilo(tamanho: 12, cor: cores.tinta)),
          ),
      ]),
    );
  }
}

class _TabelaDeParametros extends StatelessWidget {
  const _TabelaDeParametros({required this.d});
  final DefinicaoDeBloco d;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final mono = FonteBloco.mono.estilo(tamanho: 12, cor: c.tinta);
    final suave = FonteBloco.leitura.estilo(tamanho: 13, cor: c.suave);
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text('Parâmetros (${d.parametros.length}) e tunes', style: FonteBloco.titulo.estilo(tamanho: 16, cor: c.tinta, peso: FontWeight.w700)),
      children: [
        for (final p in d.parametros)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 120, child: Text(p.nome + (p.obrigatorio ? ' *' : ''), style: mono.copyWith(fontWeight: FontWeight.w700))),
              Expanded(
                child: Text(
                  [
                    p.opcoes?.join(' | ') ?? p.tipo.name,
                    if (p.padrao != null) 'padrão: ${p.padrao}',
                    ?p.nota,
                  ].join(' · '),
                  style: suave,
                ),
              ),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.only(top: 8, bottom: 8),
          child: Text('Tunes de todo bloco: ${Tunes.nomes.join(', ')}', style: suave),
        ),
      ],
    );
  }
}
