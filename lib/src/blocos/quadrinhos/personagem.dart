import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/personagens.dart';
import '../../licao/ambiente.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import 'balao_hq.dart';
import 'poses.dart';
import 'tirinha.dart';

class DefPersonagem extends DefinicaoDeBloco {
  const DefPersonagem();
  @override
  String get tipo => 'personagem';
  @override
  String get nome => 'Personagem interativo';
  @override
  String get grupo => 'Quadrinhos e personagens';
  @override
  String get descricao => 'Toque no personagem e ele fala (e muda de pose). Bom para alívio cômico e dicas escondidas.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('quem', TipoDeCampo.texto, padrao: 'moore', nota: 'fernanda | matheus | moore'),
        ParametroDeBloco('pose', TipoDeCampo.texto, nota: 'pose inicial'),
        ParametroDeBloco('falas', TipoDeCampo.lista, obrigatorio: true, nota: '{texto, pose?}[], em ordem, voltando ao início'),
        ParametroDeBloco('dica', TipoDeCampo.texto, padrao: 'toque nele'),
        ParametroDeBloco('largura', TipoDeCampo.numero, padrao: 150, nota: 'largura do personagem em px'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => PersonagemInterativo(
        quem: lerTexto(b['quem']) ?? 'moore',
        pose: lerTexto(b['pose']),
        falas: [for (final f in lerLista(b['falas'])) lerMapa(f)],
        dica: lerTexto(b['dica']) ?? 'toque nele',
        largura: lerNumero(b['largura']) ?? 150,
      );
}

class PersonagemInterativo extends StatefulWidget {
  const PersonagemInterativo({super.key, required this.quem, this.pose, required this.falas, this.dica = 'toque nele', this.largura = 150});
  final String quem, dica;
  final String? pose;
  final List<Map<String, Object?>> falas;
  final double largura;

  @override
  State<PersonagemInterativo> createState() => _PersonagemInterativoState();
}

class _PersonagemInterativoState extends State<PersonagemInterativo> {
  int _i = -1;

  Widget _corpo(String? pose) {
    final chave = chaveDaPose(widget.quem, pose);
    if (chave == null) return ImagemDoPersonagem(key: ValueKey(pose), quem: widget.quem, expressao: expressaoDaPose(widget.quem, pose), largura: widget.largura);
    return PoseNaMoldura(key: ValueKey(chave), chave: chave, largura: widget.largura * 1.25);
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final fala = _i >= 0 && widget.falas.isNotEmpty ? widget.falas[_i] : null;
    final pose = lerTexto(fala?['pose']) ?? widget.pose;
    return Semantics(
      button: true,
      label: '${widget.quem}. ${widget.dica}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          if (widget.falas.isEmpty) return;
          AmbienteDaLicao.tocar(context, Efeito.pegar);
          setState(() => _i = (_i + 1) % widget.falas.length);
        },
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: fala == null
                ? const SizedBox(height: 64)
                : Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: BalaoHQ(texto: lerTexto(fala['texto']) ?? '', tipo: lerTexto(fala['tipo']) ?? (widget.quem == 'moore' ? 'pensamento' : 'fala'), quem: widget.quem),
                    ),
                  ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 160),
            child: _corpo(pose),
          ),
          Text(widget.dica, style: FonteBloco.mao.estilo(tamanho: corpo * .8, cor: c.suave)),
        ]),
      ),
    );
  }
}
