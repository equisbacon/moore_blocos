import 'package:material_ui/material_ui.dart';
import 'package:moore_blocos/moore_blocos.dart';

/// Aba Lição: as páginas da pizza v2 montadas só com o pacote. Blocos das
/// próximas versões (tirinha, pergunta...) aparecem como aviso.
class PaginaLicao extends StatefulWidget {
  const PaginaLicao({super.key, required this.licao, required this.registro});
  final Licao licao;
  final RegistroDeBlocos registro;

  @override
  State<PaginaLicao> createState() => _PaginaLicaoState();
}

class _PaginaLicaoState extends State<PaginaLicao> {
  int pagina = 0;
  String? fundo;
  final controlador = ControladorDePagina();

  @override
  Widget build(BuildContext context) {
    final cores = TemaBlocos.coresDe(context);
    final original = widget.licao.paginas[pagina];
    final p = fundo == null ? original : Pagina.deJson({...original.toJson(), 'fundo': fundo, 'cor': '#8A53FF'});
    final faltam = {
      for (final b in widget.registro.percorrer(p.blocos))
        if (!widget.registro.conhece(b.tipo)) b.tipo,
    };
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        child: Row(children: [
          IconButton(onPressed: pagina == 0 ? null : () => setState(() => pagina--), icon: const Icon(Icons.chevron_left_rounded)),
          Expanded(
            child: Text(
              'Página ${pagina + 1} de ${widget.licao.paginas.length} · revelar: ${p.revelar}',
              textAlign: TextAlign.center,
              style: FonteBloco.titulo.estilo(tamanho: 15, cor: cores.tinta, peso: FontWeight.w700),
            ),
          ),
          IconButton(
            onPressed: pagina == widget.licao.paginas.length - 1 ? null : () => setState(() => pagina++),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ]),
      ),
      SizedBox(
        height: 44,
        child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 12), children: [
          for (final f in [null, ...Pagina.fundos])
            Padding(
              padding: const EdgeInsets.only(right: 6),
              child: ChoiceChip(label: Text(f ?? 'fundo da lição'), selected: fundo == f, onSelected: (_) => setState(() => fundo = f)),
            ),
        ]),
      ),
      if (faltam.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          child: Text('Ainda não feitos nesta versão: ${faltam.join(', ')}', style: FonteBloco.leitura.estilo(tamanho: 13, cor: cores.suave)),
        ),
      Expanded(
        child: Stack(children: [
          Positioned.fill(
            child: PaginaDeConteudo(
              key: ValueKey('${p.id}/$fundo'),
              pagina: p,
              controlador: controlador,
              aoMostrarTudo: () => setState(() {}),
            ),
          ),
          if (controlador.temMais)
            Positioned(
              right: 16,
              bottom: 16,
              child: FloatingActionButton(
                onPressed: () => setState(controlador.proximo),
                child: const Icon(Icons.arrow_downward_rounded),
              ),
            ),
        ]),
      ),
    ]);
  }
}
