import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../comum/balao.dart';
import '../licao/ambiente.dart';
import '../licao/estado.dart';
import '../tema/cores_blocos.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';
import 'analisador.dart';
import 'marca_a_mao.dart';

/// Texto rico de um bloco. O estilo base vem do [DefaultTextStyle] acima
/// (a página e os tunes põem a fonte de leitura e o alinhamento).
class TextoRico extends StatefulWidget {
  const TextoRico(this.texto, {super.key, this.estilo, this.alinhar, this.maxLinhas, this.nos});

  /// Já analisado (a capitular passa pedaços prontos).
  const TextoRico.nos(List<NoTexto> this.nos, {super.key, this.estilo, this.alinhar, this.maxLinhas}) : texto = null;

  final String? texto;
  final List<NoTexto>? nos;
  final TextStyle? estilo;
  final TextAlign? alinhar;
  final int? maxLinhas;

  @override
  State<TextoRico> createState() => _TextoRicoState();
}

class _TextoRicoState extends State<TextoRico> {
  late List<NoTexto> _nos;
  late Set<String> _vars;
  final _toques = <GestureRecognizer>[];

  @override
  void initState() {
    super.initState();
    _analisar();
  }

  @override
  void didUpdateWidget(TextoRico old) {
    super.didUpdateWidget(old);
    if (old.texto != widget.texto || old.nos != widget.nos) _analisar();
  }

  void _analisar() {
    _nos = widget.nos ?? analisarTexto(widget.texto);
    _vars = variaveisDe(_nos);
  }

  @override
  void dispose() {
    for (final t in _toques) {
      t.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ambiente = AmbienteDaLicao.maybeDe(context);
    if (_vars.isEmpty || ambiente == null) return _texto(context, ambiente);
    return ListenableBuilder(listenable: ambiente.estado, builder: (context, _) => _texto(context, ambiente));
  }

  Widget _texto(BuildContext context, AmbienteDaLicao? ambiente) {
    for (final t in _toques) {
      t.dispose();
    }
    _toques.clear();
    final base = DefaultTextStyle.of(context);
    final estilo = base.style.merge(widget.estilo);
    final m = _Montador(
      context: context,
      cores: TemaBlocos.coresDe(context),
      ambiente: ambiente,
      toques: _toques,
    );
    return Text.rich(
      TextSpan(style: estilo, children: m.spans(_nos, estilo)),
      textAlign: widget.alinhar ?? base.textAlign,
      maxLines: widget.maxLinhas,
      overflow: widget.maxLinhas == null ? null : TextOverflow.ellipsis,
    );
  }
}

class _Montador {
  _Montador({required this.context, required this.cores, required this.ambiente, required this.toques});

  final BuildContext context;
  final CoresBlocos cores;
  final AmbienteDaLicao? ambiente;
  final List<GestureRecognizer> toques;

  /// [toque] vai em cada folha: o Flutter só entrega o toque ao span mais
  /// fundo, então o reconhecedor de uma tag precisa descer até o texto.
  List<InlineSpan> spans(List<NoTexto> nos, TextStyle estilo, [GestureRecognizer? toque]) => [for (final n in nos) _span(n, estilo, toque)];

  InlineSpan _span(NoTexto n, TextStyle estilo, GestureRecognizer? toque) {
    switch (n) {
      case NoPalavras(:final texto):
        return TextSpan(text: texto, recognizer: toque);
      case NoQuebra():
        return const TextSpan(text: '\n');
      case NoVariavel(:final nome):
        final v = ambiente?.estado.variaveis[nome];
        final t = v == null ? '…' : (v is num ? formatarNumero(v) : '$v');
        return TextSpan(text: t, recognizer: toque, style: TextStyle(fontWeight: FontWeight.w700, color: cores.roxoTexto));
      case NoFormula(:final tex):
        return WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Math.tex(
            tex,
            mathStyle: MathStyle.text,
            textStyle: TextStyle(fontSize: (estilo.fontSize ?? 17) * 1.05, color: estilo.color),
            onErrorFallback: (e) => Text(tex, style: estilo),
          ),
        );
      case NoTag():
        return _tag(n, estilo, toque);
    }
  }

  InlineSpan _tag(NoTag t, TextStyle herdado, GestureRecognizer? toqueDeFora) {
    final a = t.atributos;
    TextStyle? s;
    GestureRecognizer? toque = toqueDeFora;
    switch (t.nome) {
      case 'b' || 'strong':
        s = const TextStyle(fontWeight: FontWeight.w700);
      case 'i' || 'em':
        s = const TextStyle(fontStyle: FontStyle.italic);
      case 'u':
        s = TextStyle(decoration: TextDecoration.underline, decorationColor: herdado.color);
      case 's' || 'del' || 'strike':
        s = TextStyle(decoration: TextDecoration.lineThrough, decorationColor: herdado.color);
      case 'small':
        s = TextStyle(fontSize: (herdado.fontSize ?? 17) * .85);
      case 'big':
        s = TextStyle(fontSize: (herdado.fontSize ?? 17) * 1.2);
      case 'mark':
        s = TextStyle(background: Paint()..color = _corMarca(a['data-cor']), color: cores.escuro ? cores.tinta : null);
      case 'code':
        s = FonteBloco.mono.estilo(tamanho: (herdado.fontSize ?? 17) * .9).copyWith(background: Paint()..color = cores.linha.withValues(alpha: .7));
      case 'kbd':
        return WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: cores.cartao,
              borderRadius: BorderRadius.circular(5),
              border: Border(
                top: BorderSide(color: cores.linha, width: 1.5),
                left: BorderSide(color: cores.linha, width: 1.5),
                right: BorderSide(color: cores.linha, width: 1.5),
                bottom: BorderSide(color: cores.suave, width: 3),
              ),
            ),
            child: Text(textoPuro(t.filhos), style: FonteBloco.mono.estilo(tamanho: (herdado.fontSize ?? 17) * .8, cor: cores.tinta)),
          ),
        );
      case 'sub' || 'sup':
        final f = (herdado.fontSize ?? 17) * .7;
        return WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: Transform.translate(
            offset: Offset(0, t.nome == 'sup' ? -f * .55 : f * .3),
            child: Text.rich(TextSpan(children: spans(t.filhos, herdado.copyWith(fontSize: f), toque)), style: herdado.copyWith(fontSize: f)),
          ),
        );
      case 'a':
        final termo = a['data-wiki'];
        s = TextStyle(
          color: cores.roxoTexto,
          fontWeight: FontWeight.w700,
          decoration: TextDecoration.underline,
          decorationStyle: TextDecorationStyle.dashed,
          decorationColor: cores.roxo,
        );
        if (termo != null) toque = _toque((p) => _abrirTermo(termo, p, textoPuro(t.filhos)));
      case 'span':
        if (a['data-rough'] case final tipo?) {
          final cor = a['data-cor'] == null ? null : cores.ler(a['data-cor']!);
          return WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: MarcaAMao(
              tipo: tipo,
              cor: cor,
              semente: textoPuro(t.filhos).length + 3,
              child: Text.rich(TextSpan(style: herdado, children: spans(t.filhos, herdado, toque))),
            ),
          );
        }
        if (a['data-tip'] case final dica?) {
          s = TextStyle(decoration: TextDecoration.underline, decorationStyle: TextDecorationStyle.dotted, decorationColor: cores.roxoTexto, decorationThickness: 2);
          toque = _toque((p) {
            AmbienteDaLicao.tocar(context, Efeito.dica);
            ambiente?.estado.emitir(EventoDaLicao('', 'abriu-dica', valores: {'texto': dica}));
            mostrarBalao(context, p, conteudo: TextoRico(dica));
          });
        } else if (a['data-estilo'] == 'mao') {
          s = FonteBloco.caneta.estilo(tamanho: herdado.fontSize ?? 17, cor: cores.roxoTexto);
        } else if (a['data-estilo'] == 'riscado') {
          s = TextStyle(decoration: TextDecoration.lineThrough, decorationColor: cores.vermelho, decorationThickness: 2.4);
        } else if (a['data-fala'] case final quem?) {
          s = TextStyle(
            background: Paint()..color = _corFala(quem),
            color: const Color(0xFF222222),
            fontWeight: FontWeight.w700,
          );
        } else if (a['data-cor'] case final cor?) {
          s = TextStyle(color: cores.ler(cor));
        }
    }
    final proprio = s == null ? herdado : herdado.merge(s);
    return TextSpan(style: s, children: spans(t.filhos, proprio, toque));
  }

  GestureRecognizer _toque(void Function(Offset) aoTocar) {
    final r = TapGestureRecognizer()..onTapUp = (d) => aoTocar(d.globalPosition);
    toques.add(r);
    return r;
  }

  void _abrirTermo(String termo, Offset p, String palavra) {
    AmbienteDaLicao.tocar(context, Efeito.dica);
    ambiente?.estado.emitir(EventoDaLicao('', 'abriu-termo', valores: {'termo': termo}));
    final abrir = ambiente?.aoAbrirTermo;
    if (abrir != null) return abrir(context, termo);
    final t = ambiente?.termos[termo];
    mostrarBalao(context, p, titulo: t?.titulo ?? palavra, conteudo: TextoRico(t?.texto ?? 'Termo "$termo" ainda sem verbete.'));
  }

  Color _corMarca(String? cor) => switch (cor) {
        'verde' => cores.verde.withValues(alpha: cores.escuro ? .35 : .45),
        'roxo' => cores.roxo.withValues(alpha: cores.escuro ? .45 : .28),
        'vermelho' => cores.vermelho.withValues(alpha: cores.escuro ? .45 : .28),
        'azul' => cores.azul.withValues(alpha: cores.escuro ? .45 : .32),
        _ => cores.amarelo.withValues(alpha: cores.escuro ? .45 : .6),
      };

  Color _corFala(String quem) => switch (quem) {
        'fernanda' => cores.fernanda,
        'matheus' => cores.matheus,
        _ => cores.moore,
      };
}
