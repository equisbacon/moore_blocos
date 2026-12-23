import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/botao.dart';
import '../../comum/moldura.dart';
import '../../licao/ambiente.dart';
import '../../licao/estado.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/bloco_view.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';
import '../interacao/acordeao.dart' show blocosDoItem, blocosDosItens;
import '../perguntas/pergunta.dart' show nomeDoNivel;

class DefResolvido extends DefinicaoDeBloco {
  const DefResolvido();
  @override
  String get tipo => 'resolvido';
  @override
  String get nome => 'Exercício resolvido';
  @override
  String get grupo => 'Atividades';
  @override
  String get descricao => 'Enunciado e solução revelada passo a passo. Base das lições só de questões resolvidas.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('nivel', TipoDeCampo.texto, nota: 'basico | intermediario | aprofundado'),
        ParametroDeBloco('enunciado', TipoDeCampo.textoRico, obrigatorio: true),
        ParametroDeBloco('passos', TipoDeCampo.lista, obrigatorio: true, nota: '{titulo?, blocos}[]; cada passo aceita qualquer bloco'),
      ];

  @override
  Iterable<Bloco> filhos(Bloco b) => blocosDosItens(b, 'passos');

  @override
  Widget construir(BuildContext context, Bloco b) => ExercicioResolvido(
        id: b.id,
        nivel: lerTexto(b['nivel']),
        enunciado: lerTexto(b['enunciado']) ?? '',
        titulos: [for (final p in lerLista(b['passos'])) lerTexto(lerMapa(p)['titulo']) ?? ''],
        passos: [for (final p in lerLista(b['passos'])) blocosDoItem(p)],
        semente: sementeDe(b.id),
      );
}

/// Enunciado com a solução escondida: o aluno revela um passo por vez, ou tudo.
class ExercicioResolvido extends StatefulWidget {
  const ExercicioResolvido({super.key, this.id = '', this.nivel, required this.enunciado, required this.titulos, required this.passos, this.semente = 1});

  final String id;
  final String? nivel;
  final String enunciado;
  final List<String> titulos;
  final List<List<Bloco>> passos;
  final int semente;

  @override
  State<ExercicioResolvido> createState() => _ExercicioState();
}

class _ExercicioState extends State<ExercicioResolvido> {
  int _vistos = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_vistos == 0) {
      final s = AmbienteDaLicao.maybeDe(context)?.estado.salvo(widget.id);
      final v = lerInteiro(s?['vistos']) ?? 0;
      _vistos = v.clamp(0, widget.passos.length);
    }
  }

  void _revelar(int ate) {
    final n = widget.passos.length;
    final novo = ate.clamp(0, n);
    if (novo <= _vistos) return;
    final a = AmbienteDaLicao.maybeDe(context);
    a?.sons?.tocar(Efeito.pegar);
    a?.estado.salvar(widget.id, {'vistos': novo});
    a?.estado.emitir(EventoDaLicao(widget.id, 'revelou', valores: {'passo': novo, 'de': n}));
    setState(() => _vistos = novo);
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final n = widget.passos.length;
    final acabou = _vistos >= n;
    return Moldura(
      fundo: c.cartao,
      borda: c.linha,
      raio: 18,
      semente: widget.semente,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        if ((widget.nivel ?? '').isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                decoration: BoxDecoration(color: c.roxo.withValues(alpha: .14), borderRadius: BorderRadius.circular(10)),
                child: Text(nomeDoNivel(widget.nivel!), style: FonteBloco.titulo.estilo(tamanho: corpo * .72, cor: c.roxoTexto, peso: FontWeight.w700)),
              ),
            ),
          ),
        TextoRico(widget.enunciado, estilo: FonteBloco.titulo.estilo(tamanho: corpo * 1.08, cor: c.tinta, peso: FontWeight.w700, altura: 1.4)),
        for (var i = 0; i < _vistos; i++)
          _Aparece(
            key: ValueKey('passo$i'),
            child: Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(
                  'Passo ${i + 1}${widget.titulos[i].isEmpty ? '' : ': ${widget.titulos[i]}'}',
                  style: FonteBloco.titulo.estilo(tamanho: corpo * .85, cor: c.roxoTexto, peso: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                ListaDeBlocos(widget.passos[i], espaco: 8),
              ]),
            ),
          ),
        const SizedBox(height: 14),
        Wrap(spacing: 10, runSpacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
          BotaoDeBloco(
            acabou ? 'Pronto' : 'Mostrar passo ${_vistos + 1}',
            aoTocar: acabou ? null : () => _revelar(_vistos + 1),
            semente: widget.semente,
          ),
          if (!acabou && n > 1) BotaoDeBloco('Mostrar tudo', aoTocar: () => _revelar(n), principal: false, semente: widget.semente + 1),
          if (n > 0) Text('${_vistos < n ? _vistos : n} de $n', style: TextStyle(fontSize: corpo * .8, color: c.suave)),
        ]),
      ]),
    );
  }
}

/// Entrada suave de um passo recém-aberto (opacidade e um pequeno deslize).
class _Aparece extends StatelessWidget {
  const _Aparece({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeOutCubic,
      child: child,
      builder: (context, v, filho) => Opacity(opacity: v, child: Transform.translate(offset: Offset(0, 10 * (1 - v)), child: filho)),
    );
  }
}
