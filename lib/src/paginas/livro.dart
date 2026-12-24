import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../blocos/texto/paragrafo.dart';
import '../comum/botao.dart';
import '../comum/ilustracoes.dart';
import '../comum/moldura.dart';
import '../licao/ambiente.dart';
import '../licao/estado.dart';
import '../licao/pagina_view.dart';
import '../modelo/bloco.dart';
import '../modelo/licao.dart';
import '../modelo/valores.dart';
import '../registro/bloco_view.dart';
import '../registro/definicao.dart';
import '../tema/cores_blocos.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';
import '../texto/texto_rico.dart';
import 'definicao.dart';

const _tinta = Color(0xFF2E2110);
const _tijolo = Color(0xFF7A3B12);
const _filete = Color(0xFF8C6A35);
const _caneta = Color(0xFF7A1F1F);

/// Livro antigo: folhas de papel envelhecido que se viram sobre a lombada.
class DefLivro extends DefinicaoDePagina {
  const DefLivro();

  @override
  String get tipo => 'livro';
  @override
  String get nome => 'Livro antigo';
  @override
  String get subtitulo => 'folhas viradas';
  @override
  String get descricao => 'Folhas de papel velho com cabeçalho corrente, folio, capitular e notas de margem. O avançar vira a folha.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('folhas', TipoDeCampo.lista, obrigatorio: true, nota: 'bloco[][]: cada folha é uma lista de blocos'),
        ParametroDeBloco('cabecalho', TipoDeCampo.texto),
        ParametroDeBloco('cabecalhoDir', TipoDeCampo.texto),
        ParametroDeBloco('primeiraFolha', TipoDeCampo.numero, padrao: 0, nota: 'número da primeira folha (folio)'),
        ParametroDeBloco('estiloEpoca', TipoDeCampo.opcao, padrao: '1687', opcoes: ['1687', 'medieval', 'vitoriano'], nota: 'reservado: hoje todas usam o papel de 1687'),
      ];

  @override
  Iterable<Bloco> blocos(Pagina p) sync* {
    for (final f in lerLista(p.dados['folhas'])) {
      yield* blocosDe(f);
    }
  }

  @override
  Widget construir(BuildContext context, Pagina pagina, ContextoDaPagina contexto) => PaginaDeLivro(pagina: pagina, contexto: contexto);
}

/// A paleta de papel velho para os blocos que não têm versão de época.
CoresBlocos paletaDoPapelVelho() => CoresBlocos.claro.copiar(
      fundo: const Color(0xFFE9D7A6),
      tinta: _tinta,
      suave: const Color(0xFF6B5232),
      cartao: const Color(0xFFF7EBC8),
      linha: _filete,
      narracao: const Color(0xFFEBDDB0),
      roxoTexto: _tijolo,
    );

class PaginaDeLivro extends StatefulWidget {
  const PaginaDeLivro({super.key, required this.pagina, required this.contexto});
  final Pagina pagina;
  final ContextoDaPagina contexto;

  @override
  State<PaginaDeLivro> createState() => _LivroState();
}

class _LivroState extends State<PaginaDeLivro> implements PassosDaPagina {
  late final List<List<Bloco>> _folhas = [for (final f in lerLista(widget.pagina.dados['folhas'])) blocosDe(f)];
  int _f = 0;

  @override
  bool get temMais => _f < _folhas.length - 1;
  @override
  bool get temAnterior => _f > 0;
  @override
  String? get rotuloDoAvancar => temMais ? 'Virar a folha' : null;

  @override
  void initState() {
    super.initState();
    widget.contexto.controlador?.ligar(this);
    if (_folhas.length <= 1) WidgetsBinding.instance.addPostFrameCallback((_) => widget.contexto.aoMostrarTudo?.call());
  }

  @override
  void didUpdateWidget(PaginaDeLivro old) {
    super.didUpdateWidget(old);
    if (old.contexto.controlador != widget.contexto.controlador) {
      old.contexto.controlador?.soltar(this);
      widget.contexto.controlador?.ligar(this);
    }
  }

  @override
  void dispose() {
    widget.contexto.controlador?.soltar(this);
    super.dispose();
  }

  void _ir(int novo) {
    novo = novo.clamp(0, math.max(0, _folhas.length - 1));
    if (novo == _f) return;
    final a = AmbienteDaLicao.maybeDe(context);
    setState(() => _f = novo);
    a?.sons?.tocar(Efeito.adicionar);
    a?.estado.emitir(EventoDaLicao(widget.pagina.id, 'folha', valores: {'indice': _f}));
    widget.contexto.controlador?.avisar();
    if (!temMais) widget.contexto.aoMostrarTudo?.call();
  }

  @override
  bool proximo() {
    if (!temMais) return false;
    _ir(_f + 1);
    return true;
  }

  @override
  bool anterior() {
    if (!temAnterior) return false;
    _ir(_f - 1);
    return true;
  }

  @override
  void mostrarTudo() => _ir(_folhas.length - 1);

  @override
  Widget build(BuildContext context) {
    final p = widget.pagina;
    final reduzir = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final embutido = widget.contexto.controlador == null;
    final primeira = lerInteiro(p.dados['primeiraFolha']) ?? 0;
    return TemaBlocos.trocar(
      context,
      cores: paletaDoPapelVelho(),
      child: LayoutBuilder(builder: (context, k) {
        final alto = k.maxHeight.isFinite ? k.maxHeight : 640.0;
        return SizedBox(
          height: alto,
          child: ColoredBox(
            color: const Color(0xFF5A3E24),
            child: Stack(children: [
              for (var i = _folhas.length - 1; i >= 0; i--)
                Positioned.fill(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(end: i < _f ? 1.0 : 0.0),
                    duration: reduzir ? Duration.zero : const Duration(milliseconds: 800),
                    curve: const Cubic(.5, .05, .3, 1),
                    builder: (context, t, filho) {
                      if (t >= 1) return Offstage(child: filho);
                      final m = Matrix4.identity()
                        ..setEntry(3, 2, .0007)
                        ..rotateY(-math.pi * 105 / 180 * t);
                      return IgnorePointer(
                        ignoring: i != _f,
                        child: Opacity(
                          opacity: t < .7 ? 1 : (1 - (t - .7) / .3).clamp(0.0, 1.0),
                          child: Transform(alignment: Alignment.centerLeft, transform: m, child: filho),
                        ),
                      );
                    },
                    child: _Folha(
                      blocos: _folhas[i],
                      cabecalho: lerTexto(p.dados['cabecalho']) ?? '',
                      cabecalhoDir: lerTexto(p.dados['cabecalhoDir']) ?? '',
                      numero: i + 1 + primeira,
                      folgaDeBaixo: embutido ? 70 : 24,
                    ),
                  ),
                ),
              if (embutido)
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 12,
                  child: Row(children: [
                    Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: BotaoDeBloco('‹ Folha anterior', principal: false, pequeno: true, aoTocar: temAnterior ? () => _ir(_f - 1) : null))),
                    const Spacer(),
                    Flexible(child: FittedBox(fit: BoxFit.scaleDown, child: BotaoDeBloco('Virar a folha ›', pequeno: true, aoTocar: temMais ? () => _ir(_f + 1) : null))),
                  ]),
                ),
            ]),
          ),
        );
      }),
    );
  }
}

class _Folha extends StatelessWidget {
  const _Folha({required this.blocos, required this.cabecalho, required this.cabecalhoDir, required this.numero, required this.folgaDeBaixo});
  final List<Bloco> blocos;
  final String cabecalho, cabecalhoDir;
  final int numero;
  final double folgaDeBaixo;

  @override
  Widget build(BuildContext context) {
    final corpo = TemaBlocos.tamanhoDe(context);
    final texto = FonteBloco.jornalTexto.estilo(tamanho: corpo * 19 / 17, cor: _tinta, altura: 1.5);
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: RadialGradient(center: Alignment(-.4, -.6), radius: 1.3, colors: [Color(0xFFF6EAC9), Color(0xFFE6D09C), Color(0xFFD4B675)], stops: [0, .8, 1]),
      ),
      child: Stack(children: [
        Positioned.fill(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(26, 44, 26, folgaDeBaixo),
            child: DefaultTextStyle(
              style: texto,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                Container(
                  padding: const EdgeInsets.only(bottom: 4),
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: _filete))),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    Flexible(child: Text(cabecalho, style: FonteBloco.jornalTexto.estilo(tamanho: 14, cor: _tinta).copyWith(fontStyle: FontStyle.italic))),
                    const SizedBox(width: 12),
                    Flexible(child: Text(cabecalhoDir, textAlign: TextAlign.end, style: FonteBloco.jornalTexto.estilo(tamanho: 14, cor: _tinta).copyWith(fontStyle: FontStyle.italic))),
                  ]),
                ),
                for (final b in blocos) _bloco(context, b, corpo),
                Padding(
                  padding: const EdgeInsets.only(top: 26),
                  child: Text('- $numero -', textAlign: TextAlign.center, style: FonteBloco.jornalTexto.estilo(tamanho: 15, cor: _tinta)),
                ),
              ]),
            ),
          ),
        ),
        // Sombra suave da lombada.
        Positioned(
          left: 0,
          top: 0,
          bottom: 0,
          width: 22,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(gradient: LinearGradient(colors: [const Color(0x3850320A), const Color(0x0050320A)])),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _bloco(BuildContext context, Bloco b, double corpo) {
    final d = b.dados;
    switch (b.tipo) {
      case 'titulo':
        final tam = lerInteiro(d['nivel']) == 1 ? 30.0 : 22.0;
        return Padding(
          padding: const EdgeInsets.only(top: 10, bottom: 8),
          child: DefaultTextStyle.merge(
            style: FonteBloco.livroTitulo.estilo(tamanho: tam * corpo / 17, cor: _tinta, altura: 1.1).copyWith(letterSpacing: .4),
            textAlign: TextAlign.center,
            child: TextoRico(lerTexto(d['texto']) ?? '', alinhar: TextAlign.center),
          ),
        );
      case 'paragrafo':
        final centro = lerBool(d['centro']);
        final cap = lerBool(d['capitular']);
        final t = lerTexto(d['texto']) ?? '';
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: cap && !centro
              ? Paragrafo(texto: t, capitular: true, fonteDaLetra: FonteBloco.livroTitulo, corDaLetra: _tijolo, escalaDaLetra: 3.1)
              : DefaultTextStyle.merge(
                  style: centro ? const TextStyle(fontStyle: FontStyle.italic) : const TextStyle(),
                  child: TextoRico(t, alinhar: centro ? TextAlign.center : TextAlign.justify),
                ),
        );
      case 'citacao':
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Moldura(
            fundo: const Color(0x73FFF8E1),
            borda: _filete,
            larguraBorda: 1.5,
            raio: 2,
            semente: sementeDe(b.id) + 3,
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              Text(lerTexto(d['autor']) ?? '', textAlign: TextAlign.center, style: FonteBloco.livroTitulo.estilo(tamanho: 19 * corpo / 17, cor: _tinta)),
              const SizedBox(height: 6),
              TextoRico(lerTexto(d['texto']) ?? ''),
            ]),
          ),
        );
      case 'anotacao':
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 0, 12),
          child: Transform.rotate(
            angle: -2 * math.pi / 180,
            alignment: Alignment.centerLeft,
            child: DefaultTextStyle.merge(
              style: FonteBloco.caneta.estilo(tamanho: 20 * corpo / 17 / FonteBloco.caneta.escala, cor: _caneta, altura: 1.25),
              child: TextoRico(lerTexto(d['texto']) ?? ''),
            ),
          ),
        );
      case 'imagem':
        final ilu = imagemOuIlustracao(context, d['svg'] ?? d['src'] ?? d['arquivo'], alt: lerTexto(d['alt']) ?? lerTexto(d['legenda']));
        return Padding(
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 12),
          child: Center(
            child: FractionallySizedBox(widthFactor: .72, child: ColorFiltered(colorFilter: filtroSepia, child: ilu)),
          ),
        );
      case 'divisor':
        return const Padding(padding: EdgeInsets.symmetric(vertical: 8), child: _Floreio());
      default:
        return Padding(padding: const EdgeInsets.only(bottom: 12), child: BlocoView(b));
    }
  }
}

/// Fio com losango no meio (no lugar do ❦, que a fonte não tem).
class _Floreio extends StatelessWidget {
  const _Floreio();

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'ornamento',
        child: SizedBox(height: 22, child: CustomPaint(painter: _PintorDoFloreio())),
      );
}

class _PintorDoFloreio extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2, cy = size.height / 2;
    final tr = Paint()
      ..color = _tijolo
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    final cheio = Paint()..color = _tijolo;
    final meio = math.min(size.width * .22, 90.0);
    canvas.drawLine(Offset(cx - meio, cy), Offset(cx - 14, cy), tr);
    canvas.drawLine(Offset(cx + 14, cy), Offset(cx + meio, cy), tr);
    final losango = Path()
      ..moveTo(cx, cy - 6)
      ..lineTo(cx + 6, cy)
      ..lineTo(cx, cy + 6)
      ..lineTo(cx - 6, cy)
      ..close();
    canvas.drawPath(losango, cheio);
    canvas.drawCircle(Offset(cx - 11, cy), 1.6, cheio);
    canvas.drawCircle(Offset(cx + 11, cy), 1.6, cheio);
  }

  @override
  bool shouldRepaint(_PintorDoFloreio old) => false;
}
