import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:moore_blocos/moore_blocos.dart';

/// Aba Páginas: cada tipo de página do catálogo numa moldura de celular,
/// com os botões que o app teria (voltar, avançar, mostrar tudo).
class PaginaDePaginas extends StatefulWidget {
  const PaginaDePaginas({super.key, required this.registro, required this.catalogo});
  final RegistroDeBlocos registro;
  final Map<String, Object?> catalogo;

  @override
  State<PaginaDePaginas> createState() => _PaginaDePaginasState();
}

class _PaginaDePaginasState extends State<PaginaDePaginas> {
  String tipo = 'cartas';
  bool jsonAberto = false;
  bool fim = false;
  int rodada = 0;
  ControladorDePagina controlador = ControladorDePagina();

  @override
  void initState() {
    super.initState();
    final q = Uri.base.queryParameters['pagina'];
    if (q != null && widget.registro.pagina(q) != null) tipo = q;
  }

  Map<String, Object?>? get _exemplo {
    for (final p in (widget.catalogo['paginas'] as List).cast<Map>()) {
      if (p['tipo'] == tipo) return (p['exemplo'] as Map).cast<String, Object?>();
    }
    return null;
  }

  void _trocar(String novo) => setState(() {
        tipo = novo;
        _reiniciar();
      });

  void _reiniciar() {
    jsonAberto = false;
    fim = false;
    rodada++;
    controlador = ControladorDePagina();
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final d = widget.registro.pagina(tipo)!;
    final exemplo = _exemplo;
    final largura = MediaQuery.sizeOf(context).width;
    final lado = largura >= 900;

    final celular = _Celular(
      cores: c,
      child: exemplo == null
          ? const Center(child: Text('Sem exemplo no catálogo'))
          : PaginaView(
              key: ValueKey('$tipo/$rodada'),
              pagina: Pagina.deJson(exemplo),
              controlador: controlador,
              aoMostrarTudo: () => setState(() => fim = true),
            ),
    );

    final barra = ListenableBuilder(
      listenable: controlador,
      builder: (context, _) {
        final rotulo = controlador.rotuloDoAvancar ?? (controlador.temMais ? 'Continuar' : 'Próxima página');
        final pode = controlador.temMais;
        return Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          IconButton.outlined(onPressed: controlador.temAnterior ? () => controlador.anterior() : null, icon: const Icon(Icons.chevron_left_rounded), tooltip: 'Voltar'),
          const SizedBox(width: 8),
          FilledButton(onPressed: pode ? () => controlador.proximo() : null, child: Text(pode ? rotulo : (fim ? 'Fim da página' : 'Sem passos'))),
          const SizedBox(width: 8),
          TextButton(onPressed: pode ? () => controlador.mostrarTudo() : null, child: const Text('Mostrar tudo')),
          TextButton(onPressed: () => setState(_reiniciar), child: const Text('Recomeçar')),
        ]);
      },
    );

    final texto = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Text('${d.subtitulo.isEmpty ? 'página' : d.subtitulo} · ${d.tipo}', style: FonteBloco.titulo.estilo(tamanho: 14, cor: c.roxoTexto, peso: FontWeight.w700)),
      Text(d.nome, style: FonteBloco.titulo.estilo(tamanho: 28, cor: c.tinta, peso: FontWeight.w700)),
      const SizedBox(height: 6),
      Text(d.descricao, style: FonteBloco.leitura.estilo(tamanho: 15, cor: c.suave)),
      const SizedBox(height: 12),
      _Parametros(d: d),
      if (exemplo != null) ...[
        Row(children: [
          Expanded(child: Text('Exemplo do catálogo', style: FonteBloco.titulo.estilo(tamanho: 16, cor: c.suave, peso: FontWeight.w700))),
          TextButton(onPressed: () => setState(() => jsonAberto = !jsonAberto), child: Text(jsonAberto ? 'esconder JSON' : 'JSON')),
        ]),
        for (final p in widget.registro.validarPagina(Pagina.deJson(exemplo), tipo))
          Text('• $p', style: FonteBloco.mono.estilo(tamanho: 12, cor: p.grave ? c.vermelho : c.suave)),
        if (jsonAberto)
          Container(
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: c.cartao, borderRadius: BorderRadius.circular(12), border: Border.all(color: c.linha)),
            child: SelectableText(const JsonEncoder.withIndent('  ').convert(exemplo), style: FonteBloco.mono.estilo(tamanho: 12, cor: c.tinta)),
          ),
      ],
    ]);

    final chips = SizedBox(
      height: 52,
      child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
        for (final x in widget.registro.paginas)
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(label: Text(x.nome), selected: x.tipo == tipo, onSelected: (_) => _trocar(x.tipo)),
          ),
      ]),
    );

    if (lado) {
      return Column(children: [
        chips,
        Expanded(
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Column(children: [Expanded(child: Center(child: celular)), const SizedBox(height: 10), barra]),
              ),
            ),
            Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(8, 8, 20, 40), children: [texto])),
          ]),
        ),
      ]);
    }
    return ListView(padding: const EdgeInsets.only(bottom: 40), children: [
      chips,
      const SizedBox(height: 8),
      Center(child: celular),
      const SizedBox(height: 10),
      barra,
      Padding(padding: const EdgeInsets.fromLTRB(20, 16, 20, 0), child: texto),
    ]);
  }
}

/// Moldura de celular de 390 x 780: o que a página recebe do app.
class _Celular extends StatelessWidget {
  const _Celular({required this.cores, required this.child});
  final CoresBlocos cores;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final alto = (MediaQuery.sizeOf(context).height - 230).clamp(520.0, 780.0);
    final lar = (MediaQuery.sizeOf(context).width - 24).clamp(280.0, 390.0);
    return Container(
      width: lar + 14,
      height: alto + 14,
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(color: const Color(0xFF1B1B20), borderRadius: BorderRadius.circular(34)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(27),
        child: ColoredBox(color: cores.fundo, child: child),
      ),
    );
  }
}

class _Parametros extends StatelessWidget {
  const _Parametros({required this.d});
  final DefinicaoDePagina d;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final mono = FonteBloco.mono.estilo(tamanho: 12, cor: c.tinta);
    final suave = FonteBloco.leitura.estilo(tamanho: 13, cor: c.suave);
    return ExpansionTile(
      tilePadding: EdgeInsets.zero,
      title: Text('Campos (${d.parametros.length})', style: FonteBloco.titulo.estilo(tamanho: 16, cor: c.tinta, peso: FontWeight.w700)),
      children: [
        for (final p in d.parametros)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: 120, child: Text(p.nome + (p.obrigatorio ? ' *' : ''), style: mono.copyWith(fontWeight: FontWeight.w700))),
              Expanded(child: Text([p.opcoes?.join(' | ') ?? p.tipo.name, if (p.padrao != null) 'padrão: ${p.padrao}', ?p.nota].join(' · '), style: suave)),
            ]),
          ),
      ],
    );
  }
}
