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
    'resolvido': [
      {
        'rotulo': 'Básico, com fórmula e figura nos passos',
        'bloco': {
          'id': 'res-figura',
          'type': 'resolvido',
          'data': {
            'nivel': 'basico',
            'enunciado': 'Em quantas fatias iguais a pizza foi cortada se cada fatia vale <b>45°</b>?',
            'passos': [
              {
                'titulo': 'O círculo todo',
                'blocos': [
                  {'type': 'paragrafo', 'data': {'texto': 'Uma volta completa tem 360°.'}},
                  {'type': 'imagem', 'data': {'svg': ['pizza', 8, 200], 'legenda': 'Uma pizza inteira, uma volta.'}},
                ],
              },
              {
                'titulo': 'Dividir',
                'blocos': [
                  {'type': 'latex', 'data': {'expr': '360 \\div 45 = 8', 'estilo': 'caixa'}},
                ],
              },
              {
                'titulo': 'Resposta',
                'blocos': [
                  {'type': 'anotacao', 'data': {'estilo': 'dica', 'texto': 'São 8 fatias.'}},
                ],
              },
            ],
          },
        },
      },
    ],
    'html': [
      {
        'rotulo': 'Simulação própria: o diâmetro muda a área',
        'bloco': {
          'id': 'html-area',
          'type': 'html',
          'data': {
            'altura': 150,
            'titulo': 'Área pelo diâmetro',
            'html': '<label>Diâmetro: <input id="d" type="range" min="10" max="60" value="30" style="width:60%"> <b id="v">30</b> cm</label><p>Área: <b id="a">707</b> cm²</p><p style="color:#777">Dobrar o diâmetro quadruplica a área.</p>',
            'js': "d.oninput=()=>{v.textContent=d.value;a.textContent=Math.round(Math.PI*Math.pow(d.value/2,2))}",
          },
        },
      },
    ],
    'codigo': [
      {
        'rotulo': 'Faixa destacada e linha longa (rola de lado)',
        'bloco': {
          'id': 'cod-js',
          'type': 'codigo',
          'data': {
            'linguagem': 'javascript',
            'destacar': ['2-3'],
            'codigo': 'const area = (d) => Math.PI * (d / 2) ** 2;\nconst gigante = area(45);\nconst media = area(30);\nconsole.log(`A gigante tem \${(gigante / media).toFixed(2)} vezes a área da média, mas só \${(45 / 30).toFixed(2)} vezes o diâmetro.`);\n',
          },
        },
      },
      {
        'rotulo': 'Sem números de linha',
        'bloco': {
          'id': 'cod-sh',
          'type': 'codigo',
          'data': {'linguagem': 'terminal', 'numeros': false, 'codigo': 'dart pub get\nflutter test'},
        },
      },
    ],
    'piu': [
      {
        'rotulo': 'Perfil novo, sem imagem (apelido y)',
        'bloco': {
          'id': 'y-novo',
          'type': 'y',
          'data': {
            'quem': 'Dona Cida',
            'usuario': '@cida_da_padaria',
            'quando': '5 min',
            'texto': 'Quem disse que <b>pizza</b> não é <i>matemática</i>? Hoje cortei em 12 e sobrou só 1. Alguém explica?',
            'curtidas': 1280,
            'repiu': '96',
            'views': '12 mil',
          },
        },
      },
    ],
    'fotogram': [
      {
        'rotulo': 'Uma foto só, sem local (apelido insta)',
        'bloco': {
          'id': 'insta-uma',
          'type': 'insta',
          'data': {
            'quem': 'matheus',
            'imagens': [['pizza', 6, 300]],
            'curtidas': 12,
            'legenda': 'A parte maior é <b>minha</b>.',
          },
        },
      },
    ],
    'chat': [
      {
        'rotulo': 'Conversa de dois, sem cabeçalho',
        'bloco': {
          'id': 'chat-dupla',
          'type': 'chat',
          'data': {
            'eu': 'matheus',
            'mensagens': [
              {'quem': 'fernanda', 'hora': '21:40', 'texto': 'Você conferiu o <b>raio</b> da pizza grande?'},
              {'quem': 'matheus', 'hora': '21:41', 'texto': 'Conferi. 22,5 cm.'},
              {'quem': 'fernanda', 'hora': '21:41', 'texto': 'Então a área dá \$\\pi \\cdot 22{,}5^2\$.'},
              {'quem': 'matheus', 'hora': '21:42', 'texto': 'Eu só queria saber se enche.'},
            ],
          },
        },
      },
    ],
    'notificacao': [
      {
        'rotulo': 'Duas notificações empilhadas',
        'bloco': {
          'id': 'notif-duas',
          'type': 'container',
          'data': {
            'preset': 'nenhum',
            'blocos': [
              {'id': 'nt1', 'type': 'notificacao', 'data': {'app': 'Banco do Raio', 'cor': '#1F6FB2', 'titulo': 'Compra aprovada', 'texto': 'R\$ 62,00 em Pizzaria do Raio.', 'quando': '20:14'}},
              {'id': 'nt2', 'type': 'notificacao', 'data': {'app': 'Mensagens', 'cor': '#127A43', 'titulo': 'Fernanda', 'texto': 'Chegou a pizza?', 'quando': '20:15'}},
            ],
          },
        },
      },
    ],
    'manchete': [
      {
        'rotulo': 'Com marcação no texto (uma coluna)',
        'bloco': {
          'id': 'manchete-marca',
          'type': 'manchete',
          'data': {
            'jornal': 'O Diário da Fração',
            'data': 'Domingo, 22 de dezembro',
            'preco': 'R\$ 2,00',
            'titulo': 'Pizza de <b>45 cm</b> vale mais que duas de 30',
            'texto': 'A conta é simples: a área vale \$\\pi r^2\$, então dobrar o diâmetro <b>quadruplica</b> a pizza. Duas pizzas de 30 cm somam <i>1 414 cm²</i>; a de 45 cm tem <i>1 590 cm²</i>.',
          },
        },
      },
    ],
    'paragrafo': [
      {
        'rotulo': 'Todos os recursos de texto',
        'bloco': {
          'id': 'par-todos',
          'type': 'paragrafo',
          'data': {
            'texto': 'A pizza gigante tem <b>45 cm</b> de diâmetro e as duas médias, <i>30 cm</i> cada. O <span data-tip="Metade do diâmetro. Toque de novo para fechar.">raio</span> da gigante é 22,5 cm; a palavra <a data-wiki="hipotenusa">hipotenusa</a> nem aparece aqui, mas a <a data-wiki="inercia">inércia</a> do Matheus faz ele pedir a maior. '
                'A área é \$\\pi r^2\$, ou seja, \$\\pi \\cdot 22{,}5^2 \\approx 1\\,590\\ \\text{cm}^2\$. Quem somou os diâmetros fez <s>30 + 30 = 60</s> <span data-estilo="riscado">60 cm de pizza</span>, e a conta não fecha. '
                '<span data-fala="fernanda">Fernanda</span> sublinha o que importa: <mark><u>área cresce com o quadrado</u></mark>. <span data-fala="matheus">Matheus</span> só quer comer. <span data-fala="moore">Moore</span> dorme em cima do cálculo. '
                'Em letra de <span data-estilo="mao">mão</span> também vale. Marcas: <mark>amarelo</mark>, <mark data-cor="verde">verde</mark>, <mark data-cor="roxo">roxo</mark>, <mark data-cor="vermelho">vermelho</mark>. '
                'No código, <code>area(45)</code> e <kbd>Enter</kbd>. Medidas: H<sub>2</sub>O, cm<sup>2</sup>.',
          },
        },
      },
      {
        'rotulo': 'Capitular com dica e termo da wiki',
        'bloco': {
          'id': 'par-cap',
          'type': 'paragrafo',
          'data': {
            'capitular': true,
            'texto': 'Era uma vez uma pizza de 45 centímetros e duas de 30. Mesmo preço. O Matheus já tinha escolhido antes de alguém terminar a <span data-tip="Dizer em voz alta o que está pensando.">frase</span>, e a Fernanda abriu o caderno para calcular o <a data-wiki="raio">raio</a> de cada uma.',
          },
        },
      },
    ],
    'seta': [
      {
        'rotulo': 'Entre blocos: esquerda, centro e direita',
        'bloco': {
          'id': 'seta-posicoes',
          'type': 'container',
          'data': {
            'estilo': 'cor',
            'blocos': [
              {'id': 's-t1', 'type': 'paragrafo', 'data': {'texto': 'Diâmetro dobra'}},
              {'id': 's-a1', 'type': 'seta', 'data': {'modo': 'entre', 'posicao': 'esquerda'}},
              {'id': 's-t2', 'type': 'paragrafo', 'data': {'texto': 'O raio dobra também'}},
              {'id': 's-a2', 'type': 'seta', 'data': {'modo': 'entre', 'posicao': 'centro'}},
              {'id': 's-t3', 'type': 'paragrafo', 'data': {'texto': 'Área fica 4 vezes maior'}},
              {'id': 's-a3', 'type': 'seta', 'data': {'modo': 'entre', 'posicao': 'direita', 'curva': true}},
              {'id': 's-t4', 'type': 'paragrafo', 'data': {'texto': 'E o comprimento da borda, só 2 vezes'}},
            ],
          },
        },
      },
    ],
    'tirinha': [
      {
        'rotulo': 'Pizza em quatro quadros',
        'bloco': {
          'id': 'tir-pizza',
          'type': 'tirinha',
          'data': {
            'quadros': [
              {
                'cenario': 'sala',
                'variante': 1,
                'personagens': [
                  {'quem': 'fernanda', 'pose': 'normal'},
                  {'quem': 'matheus', 'pose': 'celular'},
                ],
                'baloes': [
                  {'quem': 'matheus', 'texto': 'Achei uma promoção. A gigante custa o mesmo que duas médias.'},
                ],
              },
              {
                'cenario': 'sala',
                'variante': 1,
                'personagens': [
                  {'quem': 'fernanda', 'pose': 'desconfiada'},
                  {'quem': 'matheus', 'pose': 'convencido'},
                ],
                'baloes': [
                  {'quem': 'fernanda', 'texto': 'Isso é pizza ou pegadinha?'},
                  {'quem': 'matheus', 'texto': 'As duas.'},
                ],
              },
              {
                'cenario': 'almofada',
                'personagens': [
                  {'quem': 'moore', 'pose': 'dormindo', 'animado': 'respirar', 'aoTocar': 'espiando'},
                ],
                'baloes': [
                  {'quem': 'moore', 'texto': 'Pizza é redonda. Eu também, quando durmo.'},
                ],
                'efeitos': [
                  {'tipo': 'zz'},
                ],
                'toque': true,
              },
              {
                'cenario': 'foco',
                'personagens': [
                  {'quem': 'fernanda', 'pose': 'apontando'},
                  {'quem': 'matheus', 'pose': 'gritando'},
                ],
                'baloes': [
                  {'quem': 'fernanda', 'texto': 'Me dá cinco minutos!'},
                  {'quem': 'matheus', 'texto': 'O motoboy não espera!', 'tipo': 'grito'},
                ],
                'efeitos': [
                  {'tipo': 'suor', 'quem': 'fernanda'},
                  {'tipo': 'ono', 'texto': 'TOC TOC', 'quem': 'matheus'},
                ],
              },
            ],
          },
        },
      },
      {
        'rotulo': 'Entregador e narração',
        'bloco': {
          'id': 'tir-porta',
          'type': 'tirinha',
          'data': {
            'quadros': [
              {
                'cenario': 'porta',
                'personagens': [
                  {'quem': 'entregador', 'pose': 'caixa', 'x': .62},
                  {'quem': 'moore', 'pose': 'alerta', 'x': .22},
                ],
                'baloes': [
                  {'quem': '', 'texto': 'Às 20h07, alguém bateu na porta.', 'tipo': 'narracao'},
                  {'quem': 'entregador', 'texto': 'Pizza gigante para o Matheus!'},
                  {'quem': 'moore', 'texto': 'Gigante quer dizer que sobra pra mim?', 'tipo': 'pensamento'},
                ],
                'efeitos': [
                  {'tipo': 'exclamacao', 'quem': 'moore'},
                ],
              },
              {
                'cenario': 'noite',
                'personagens': [
                  {'quem': 'matheus', 'pose': 'sorrindo', 'x': .3},
                  {'quem': 'fernanda', 'pose': 'pensando', 'x': .74},
                ],
                'baloes': [
                  {'quem': 'matheus', 'texto': 'Chegou! Quarenta e cinco centímetros de felicidade.'},
                  {'quem': 'fernanda', 'texto': 'Falta conferir se são mesmo.', 'tipo': 'sussurro'},
                ],
                'efeitos': [
                  {'tipo': 'brilho', 'quem': 'matheus'},
                ],
              },
            ],
          },
        },
      },
      {
        'rotulo': 'Cenários e variantes',
        'bloco': {
          'id': 'tir-cenarios',
          'type': 'tirinha',
          'data': {
            'sequencia': false,
            'quadros': [
              for (final (cen, v, pose, quem, fala) in [
                ('sala', 0, 'feliz', 'moore', 'Sala, janela de noite.'),
                ('sala', 2, 'planejando', 'moore', 'Sala, outra parede.'),
                ('quarto', 0, 'feliz', 'moore', 'Quarto.'),
                ('cozinha', 0, 'fome', 'moore', 'Cozinha. Tem fome aqui.'),
                ('rua', 0, 'alerta', 'moore', 'Rua.'),
                ('escola', 0, 'planejando', 'moore', 'Escola.'),
                ('laboratorio', 0, 'feliz', 'moore', 'Laboratório.'),
                ('tom', 1, 'feliz', 'moore', 'Fundo de cor com retícula.'),
              ])
                {
                  'cenario': cen,
                  'variante': v,
                  'personagens': [
                    {'quem': quem, 'pose': pose},
                  ],
                  'baloes': [
                    {'quem': quem, 'texto': fala, 'tipo': 'fala'},
                  ],
                },
            ],
          },
        },
      },
    ],
    'animacao': [
      {
        'rotulo': 'Moore em corpo inteiro',
        'bloco': {
          'id': 'anim-moore',
          'type': 'animacao',
          'data': {
            'quadros': ['hq:moore:planejando', 'hq:moore:alerta', 'hq:moore:fome', 'hq:moore:feliz'],
            'ms': 800,
            'legenda': 'Quatro poses, 800 ms cada. Toque para pausar.',
            'descricao': 'Moore mudando de pose',
            'largura': '60%',
          },
        },
      },
      {
        'rotulo': 'Fernanda reagindo',
        'bloco': {
          'id': 'anim-fer',
          'type': 'animacao',
          'data': {
            'quadros': ['hq:fernanda:normal', 'hq:fernanda:desconfiada', 'hq:fernanda:pensando', 'hq:fernanda:sorrindo', 'hq:fernanda:rindo'],
            'ms': 700,
            'legenda': 'Cinco quadros, 700 ms.',
            'largura': '50%',
          },
        },
      },
    ],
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
