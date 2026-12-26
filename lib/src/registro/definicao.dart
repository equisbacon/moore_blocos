import 'package:flutter/widgets.dart';

import '../modelo/bloco.dart';
import '../modelo/valores.dart';

/// Tipo de um parâmetro, para validar o JSON e montar editores.
enum TipoDeCampo { texto, textoRico, latex, numero, bool, opcao, cor, medida, asset, lista, objeto, blocos, colunas, qualquer }

/// Um parâmetro de bloco, como na tabela do catálogo.
class ParametroDeBloco {
  const ParametroDeBloco(this.nome, this.tipo, {this.padrao, this.opcoes, this.nota, this.obrigatorio = false});

  final String nome;
  final TipoDeCampo tipo;
  final Object? padrao;

  /// Valores aceitos, quando [tipo] é [TipoDeCampo.opcao].
  final List<String>? opcoes;
  final String? nota;
  final bool obrigatorio;

  Map<String, Object?> toJson() => {
        'nome': nome,
        'tipo': tipo.name,
        'padrao': ?padrao,
        'opcoes': ?opcoes,
        'nota': ?nota,
        if (obrigatorio) 'obrigatorio': true,
      };
}

/// Problema achado pelo validador. [caminho] diz onde (`p3.b12.estilo`).
class Problema {
  const Problema(this.caminho, this.mensagem, {this.grave = false});

  final String caminho;
  final String mensagem;

  /// Grave impede o bloco de aparecer direito; o resto é aviso.
  final bool grave;

  @override
  String toString() => '$caminho: $mensagem';
}

/// Definição de um tipo de bloco: nome, grupo, parâmetros e como desenhar.
abstract class DefinicaoDeBloco {
  const DefinicaoDeBloco();

  /// Campo `type` do JSON.
  String get tipo;
  String get nome;

  /// Grupo do catálogo (Texto e estrutura, Destaques, Layout...).
  String get grupo;
  String get descricao => '';

  /// Outros nomes aceitos no `type` (ex.: `simulacao` para `interativo`).
  List<String> get apelidos => const [];
  List<ParametroDeBloco> get parametros;

  /// Campos com blocos filhos, para validar e percorrer a árvore. Valores
  /// em [camposDeColunas] são listas de listas de blocos.
  List<String> get camposDeBlocos => const [];
  List<String> get camposDeColunas => const [];

  Widget construir(BuildContext context, Bloco bloco);

  /// Blocos filhos diretos.
  Iterable<Bloco> filhos(Bloco b) sync* {
    for (final c in camposDeBlocos) {
      yield* b.filhos(c);
    }
    for (final c in camposDeColunas) {
      for (final col in lerLista(b.dados[c])) {
        for (final x in lerLista(col)) {
          if (x is Map) yield Bloco.deJson(x);
        }
      }
    }
  }

  /// Confere os parâmetros conhecidos. Blocos com regra própria
  /// sobrescrevem e chamam `super.validar`.
  List<Problema> validar(Bloco b, String caminho) {
    final p = <Problema>[];
    for (final par in parametros) {
      final v = b.dados[par.nome];
      if (v == null) {
        if (par.obrigatorio) p.add(Problema('$caminho.${par.nome}', 'obrigatório', grave: true));
        continue;
      }
      final erro = _conferir(par, v);
      if (erro != null) p.add(Problema('$caminho.${par.nome}', erro));
    }
    return p;
  }

  String? _conferir(ParametroDeBloco par, Object v) {
    switch (par.tipo) {
      case TipoDeCampo.opcao:
        final s = lerTexto(v);
        if (s == null || !(par.opcoes ?? const []).contains(s)) return 'valor "$v" não existe; use ${par.opcoes!.join(' | ')}';
      case TipoDeCampo.numero:
        if (lerNumero(v) == null) return 'esperava número, veio "$v"';
      case TipoDeCampo.bool:
        if (v is! bool && lerTexto(v) == null) return 'esperava true ou false';
      case TipoDeCampo.texto || TipoDeCampo.textoRico || TipoDeCampo.latex:
        if (v is! String && v is! num) return 'esperava texto';
      case TipoDeCampo.medida:
        if (Medida.ler(v) == null) return 'medida "$v" não entendida (use 240, "240px" ou "70%")';
      case TipoDeCampo.lista || TipoDeCampo.blocos || TipoDeCampo.colunas:
        if (v is! List) return 'esperava lista';
      case TipoDeCampo.objeto:
        if (v is! Map) return 'esperava objeto';
      case TipoDeCampo.cor || TipoDeCampo.asset || TipoDeCampo.qualquer:
        break;
    }
    return null;
  }
}
