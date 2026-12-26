import 'dart:async';

import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import 'package:flutter/widgets.dart';

import '../../comum/botao.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';

class DefCodigo extends DefinicaoDeBloco {
  const DefCodigo();
  @override
  String get tipo => 'codigo';
  @override
  String get nome => 'Código';
  @override
  String get grupo => 'Código';
  @override
  String get descricao => 'Bloco de código com cópia, numeração e linhas destacadas. Para lições de computação.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('codigo', TipoDeCampo.texto, obrigatorio: true),
        ParametroDeBloco('linguagem', TipoDeCampo.texto),
        ParametroDeBloco('numeros', TipoDeCampo.bool, padrao: true),
        ParametroDeBloco('destacar', TipoDeCampo.lista, nota: 'linhas (a partir de 1) ou faixas "2-4"'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => BlocoDeCodigo(
        codigo: lerTexto(b['codigo']) ?? '',
        linguagem: lerTexto(b['linguagem']),
        numeros: lerBool(b['numeros'], true),
        destacar: linhasDestacadas(b['destacar']),
      );
}

/// Linhas (a partir de 1) de `destacar`: números soltos ou faixas como "2-4".
Set<int> linhasDestacadas(Object? v) {
  final r = <int>{};
  for (final x in lerLista(v)) {
    final n = lerInteiro(x);
    if (n != null) {
      r.add(n);
      continue;
    }
    final m = RegExp(r'^\s*(\d+)\s*-\s*(\d+)\s*$').firstMatch('$x');
    if (m != null) {
      final a = int.parse(m[1]!), z = int.parse(m[2]!);
      for (var i = a; i <= z && i - a < 500; i++) {
        r.add(i);
      }
    }
  }
  return r;
}

class BlocoDeCodigo extends StatefulWidget {
  const BlocoDeCodigo({super.key, required this.codigo, this.linguagem, this.numeros = true, this.destacar = const {}});
  final String codigo;
  final String? linguagem;
  final bool numeros;
  final Set<int> destacar;

  @override
  State<BlocoDeCodigo> createState() => _CodigoState();
}

class _CodigoState extends State<BlocoDeCodigo> {
  String _rotulo = 'Copiar';
  Timer? _volta;

  @override
  void dispose() {
    _volta?.cancel();
    super.dispose();
  }

  Future<void> _copiar() async {
    String novo;
    try {
      await Clipboard.setData(ClipboardData(text: widget.codigo));
      novo = 'Copiado';
    } catch (_) {
      novo = 'Selecione e copie';
    }
    if (!mounted) return;
    setState(() => _rotulo = novo);
    _volta?.cancel();
    _volta = Timer(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _rotulo = 'Copiar');
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final tam = (corpo * .82).clamp(12.0, 16.0);
    var linhas = widget.codigo.replaceAll('\t', '    ').split('\n');
    if (linhas.length > 1 && linhas.last.isEmpty) linhas = linhas.sublist(0, linhas.length - 1);
    final larguraNum = '${linhas.length}'.length;
    // Sem ligaduras: `=>` e `**` aparecem como o aluno vai digitar.
    final estiloCodigo = FonteBloco.codigo.estilo(tamanho: tam, cor: c.tinta).copyWith(fontFeatures: const [FontFeature.disable('liga'), FontFeature.disable('calt')]);
    final fundoCodigo = c.escuro ? const Color(0xFF1E1E22) : const Color(0xFFFBFAFF);
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: DecoratedBox(
        decoration: BoxDecoration(border: Border.all(color: c.linha, width: 2), borderRadius: BorderRadius.circular(14)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Container(
            color: c.narracao,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Flexible(
                child: Text(
                  (widget.linguagem ?? '').isEmpty ? 'código' : widget.linguagem!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FonteBloco.codigo.estilo(tamanho: tam * .92, cor: c.tinta, peso: FontWeight.w700),
                ),
              ),
              BotaoDeBloco(_rotulo, aoTocar: _copiar, principal: false, pequeno: true),
            ]),
          ),
          ColoredBox(
            color: fundoCodigo,
            child: LayoutBuilder(builder: (context, k) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: k.maxWidth),
                  child: IntrinsicWidth(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                        for (var i = 0; i < linhas.length; i++)
                          Container(
                            color: widget.destacar.contains(i + 1) ? c.amarelo.withValues(alpha: .3) : null,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              if (widget.numeros)
                                Padding(
                                  padding: const EdgeInsets.only(right: 10),
                                  child: Text('${i + 1}'.padLeft(larguraNum), style: estiloCodigo.copyWith(color: c.suave)),
                                ),
                              Text(linhas[i].isEmpty ? ' ' : linhas[i], softWrap: false, style: estiloCodigo),
                            ]),
                          ),
                      ]),
                    ),
                  ),
                ),
              );
            }),
          ),
        ]),
      ),
    );
  }
}
