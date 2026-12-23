import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/botao.dart';
import '../../comum/moldura.dart';
import '../../licao/ambiente.dart';
import '../../licao/estado.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class DefDicas extends DefinicaoDeBloco {
  const DefDicas();
  @override
  String get tipo => 'dicas';
  @override
  String get nome => 'Dicas progressivas';
  @override
  String get grupo => 'Atividades';
  @override
  String get descricao => 'O aluno pede dicas uma por vez, da mais vaga para a mais direta.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('problema', TipoDeCampo.textoRico, obrigatorio: true),
        ParametroDeBloco('dicas', TipoDeCampo.lista, obrigatorio: true, nota: 'texto rico[] em ordem, da mais vaga para a mais direta'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => DicasProgressivas(
        id: b.id,
        problema: lerTexto(b['problema']) ?? '',
        dicas: [for (final d in lerLista(b['dicas'])) lerTexto(d) ?? ''],
        semente: sementeDe(b.id),
      );
}

class DicasProgressivas extends StatefulWidget {
  const DicasProgressivas({super.key, this.id = '', required this.problema, required this.dicas, this.semente = 1});
  final String id, problema;
  final List<String> dicas;
  final int semente;

  @override
  State<DicasProgressivas> createState() => _DicasState();
}

class _DicasState extends State<DicasProgressivas> {
  int _abertas = 0;
  bool _lido = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_lido) return;
    _lido = true;
    final s = AmbienteDaLicao.maybeDe(context)?.estado.salvo(widget.id);
    _abertas = (lerInteiro(s?['abertas']) ?? 0).clamp(0, widget.dicas.length);
  }

  void _pedir() {
    if (_abertas >= widget.dicas.length) return;
    final a = AmbienteDaLicao.maybeDe(context);
    a?.sons?.tocar(Efeito.dica);
    setState(() => _abertas++);
    a?.estado.salvar(widget.id, {'abertas': _abertas});
    a?.estado.emitir(EventoDaLicao(widget.id, 'abriu-dica', valores: {'dica': _abertas, 'de': widget.dicas.length}));
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final n = widget.dicas.length;
    final restam = n - _abertas;
    final rotulo = n == 0
        ? 'Sem dicas'
        : restam == 0
            ? 'Acabaram as dicas'
            : _abertas == 0
                ? 'Quero uma dica ($n ${n == 1 ? 'disponível' : 'disponíveis'})'
                : 'Mais uma dica ($restam ${restam == 1 ? 'restante' : 'restantes'})';
    return Moldura(
      fundo: c.cartao,
      borda: c.linha,
      raio: 18,
      semente: widget.semente,
      padding: const EdgeInsets.all(16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        TextoRico(widget.problema, estilo: FonteBloco.titulo.estilo(tamanho: corpo * 1.05, cor: c.tinta, peso: FontWeight.w700, altura: 1.4)),
        for (var i = 0; i < _abertas; i++)
          _Entra(
            key: ValueKey('dica$i'),
            child: Container(
              margin: const EdgeInsets.only(top: 8),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: c.atencao, borderRadius: BorderRadius.circular(12)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Dica ${i + 1}. ', style: FonteBloco.titulo.estilo(tamanho: corpo * .88, cor: c.roxoTexto, peso: FontWeight.w700)),
                Expanded(child: TextoRico(widget.dicas[i], estilo: TextStyle(fontSize: corpo * .94))),
              ]),
            ),
          ),
        const SizedBox(height: 12),
        Align(
          alignment: Alignment.centerLeft,
          child: BotaoDeBloco(rotulo, aoTocar: restam > 0 ? _pedir : null, semente: widget.semente),
        ),
      ]),
    );
  }
}

class _Entra extends StatelessWidget {
  const _Entra({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOutBack,
      child: child,
      builder: (context, v, filho) => Opacity(opacity: v.clamp(0.0, 1.0), child: Transform.scale(scale: .94 + .06 * v, alignment: Alignment.topLeft, child: filho)),
    );
  }
}
