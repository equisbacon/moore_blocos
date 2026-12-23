
import 'package:flutter/widgets.dart';

import '../../comum/moldura.dart' show sementeDe;
import '../../comum/rascunho.dart';
import '../../licao/ambiente.dart';
import '../../licao/estado.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';

class DefHtml extends DefinicaoDeBloco {
  const DefHtml();
  @override
  String get tipo => 'html';
  @override
  String get nome => 'HTML personalizado';
  @override
  String get grupo => 'Atividades';
  @override
  String get descricao => 'Código próprio rodando isolado (WebView ou iframe com sandbox). Para experimento único que não vale virar componente. Avisa a lição por postMessage.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('html', TipoDeCampo.texto, nota: 'marcação'),
        ParametroDeBloco('js', TipoDeCampo.texto, nota: 'script'),
        ParametroDeBloco('arquivo', TipoDeCampo.asset, nota: 'em vez de colar o código'),
        ParametroDeBloco('url', TipoDeCampo.texto, nota: 'página pronta, em vez de colar o código'),
        ParametroDeBloco('altura', TipoDeCampo.medida, padrao: 220),
        ParametroDeBloco('conta', TipoDeCampo.bool, padrao: false, nota: 'se o resultado entra no progresso'),
        ParametroDeBloco('titulo', TipoDeCampo.texto, nota: 'nome para leitores de tela'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => PaginaWebNaLicao(
        id: b.id,
        pagina: PaginaIncorporada(
          altura: lerNumero(b['altura'])?.toDouble() ?? 220,
          titulo: lerTexto(b['titulo']) ?? 'HTML personalizado',
          html: lerTexto(b['html']),
          js: lerTexto(b['js']),
          url: lerTexto(b['url']),
          arquivo: lerTexto(b['arquivo']),
        ),
        rotulo: 'HTML personalizado',
        detalhe: 'Roda isolado, num WebView do app, com a altura abaixo. Só o app liga esse WebView.',
        conta: lerBool(b['conta']),
        semente: sementeDe(b.id),
      );
}

class DefIncorporar extends DefinicaoDeBloco {
  const DefIncorporar();
  @override
  String get tipo => 'incorporar';
  @override
  String get nome => 'Incorporar por link';
  @override
  String get grupo => 'Atividades';
  @override
  String get descricao => 'Página externa (GeoGebra, PhET, Desmos) dentro da lição.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('servico', TipoDeCampo.texto),
        ParametroDeBloco('url', TipoDeCampo.texto, obrigatorio: true),
        ParametroDeBloco('altura', TipoDeCampo.medida, padrao: 400),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) {
    final servico = lerTexto(b['servico']) ?? '';
    return PaginaWebNaLicao(
      id: b.id,
      pagina: PaginaIncorporada(
        altura: lerNumero(b['altura'])?.toDouble() ?? 400,
        titulo: servico.isEmpty ? 'Página externa' : servico,
        url: lerTexto(b['url']),
      ),
      rotulo: servico.isEmpty ? 'Página externa' : servico,
      detalhe: 'No app, a página abre aqui dentro.',
      semente: sementeDe(b.id),
    );
  }
}

/// Entrega a página ao [ConstrutorDeWeb] do app. Sem ele, mostra o quadro
/// tracejado. Resultados que o conteúdo avisa viram feedback e evento.
class PaginaWebNaLicao extends StatefulWidget {
  const PaginaWebNaLicao({super.key, this.id = '', required this.pagina, required this.rotulo, required this.detalhe, this.conta = false, this.semente = 1});

  final String id, rotulo, detalhe;
  final PaginaIncorporada pagina;
  final bool conta;
  final int semente;

  @override
  State<PaginaWebNaLicao> createState() => _PaginaWebState();
}

class _PaginaWebState extends State<PaginaWebNaLicao> {
  bool? _acertou;

  void _resultado(bool correto) {
    AmbienteDaLicao.maybeDe(context)?.estado.emitir(EventoDaLicao(widget.id, 'resultado', correto: correto, valores: {'conta': widget.conta}));
    if (mounted) setState(() => _acertou = correto);
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final p = widget.pagina;
    final construtor = AmbienteDaLicao.maybeDe(context)?.construtorDeWeb;
    final pagina = PaginaIncorporada(altura: p.altura, titulo: p.titulo, html: p.html, js: p.js, url: p.url, arquivo: p.arquivo, aoResultado: _resultado);
    final Widget miolo = construtor != null
        ? SizedBox(height: p.altura, child: construtor(context, pagina))
        : CustomPaint(
            painter: _PintorTracejado(c.linha, widget.semente),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(widget.rotulo, textAlign: TextAlign.center, style: FonteBloco.titulo.estilo(tamanho: corpo * 1.05, cor: c.tinta, peso: FontWeight.w700)),
                if ((p.url ?? '').isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(p.url!, textAlign: TextAlign.center, style: FonteBloco.codigo.estilo(tamanho: corpo * .78, cor: c.suave)),
                  ),
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('${widget.detalhe} Altura: ${p.altura.round()} px.', textAlign: TextAlign.center, style: TextStyle(fontSize: corpo * .88, color: c.suave, height: 1.35)),
                ),
              ]),
            ),
          );
    return Semantics(
      container: true,
      label: p.titulo,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        miolo,
        if (_acertou != null)
          Semantics(
            liveRegion: true,
            child: Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(color: _acertou! ? c.ok : c.ruim, borderRadius: BorderRadius.circular(12)),
              child: Text(_acertou! ? 'Acertou!' : 'Ainda não.', style: TextStyle(fontWeight: FontWeight.w700, fontSize: corpo * .94, color: c.tinta)),
            ),
          ),
      ]),
    );
  }
}

class _PintorTracejado extends CustomPainter {
  const _PintorTracejado(this.cor, this.semente);
  final Color cor;
  final int semente;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius((Offset.zero & size).deflate(1), const Radius.circular(14));
    final caminho = tracejar(tremer(Path()..addRRect(r), amp: .9, semente: semente), traco: 7, vao: 5);
    canvas.drawPath(
      caminho,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..color = cor,
    );
  }

  @override
  bool shouldRepaint(_PintorTracejado o) => o.cor != cor || o.semente != semente;
}
