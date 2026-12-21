import 'package:flutter/widgets.dart';

import '../comum/moldura.dart';
import '../licao/ambiente.dart';
import '../modelo/bloco.dart';
import '../tema/fontes.dart';
import '../tema/tema_blocos.dart';
import '../tunes/envoltorio.dart';

/// Desenha um bloco pelo registro do [AmbienteDaLicao], com os tunes.
/// Tipo desconhecido vira uma caixa de aviso, sem quebrar a lição.
class BlocoView extends StatelessWidget {
  const BlocoView(this.bloco, {super.key});

  final Bloco bloco;

  @override
  Widget build(BuildContext context) {
    final d = AmbienteDaLicao.de(context).registro.definicao(bloco.tipo);
    final Widget miolo = d == null ? AvisoDeBloco('Bloco "${bloco.tipo}" ainda não existe no pacote.') : d.construir(context, bloco);
    return EnvoltorioDeTunes(tunes: bloco.tunes, semente: sementeDe(bloco.id), child: miolo);
  }
}

/// Lista vertical de blocos com o espaço padrão entre eles (14 px).
/// Bloco com `tunes.espaco` usa o dele no lugar.
class ListaDeBlocos extends StatelessWidget {
  const ListaDeBlocos(this.blocos, {super.key, this.espaco = 14, this.alinhar = CrossAxisAlignment.stretch});

  final List<Bloco> blocos;
  final double espaco;
  final CrossAxisAlignment alinhar;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: alinhar,
        children: [
          for (var i = 0; i < blocos.length; i++)
            Padding(
              padding: EdgeInsets.only(top: i == 0 || blocos[i].tunes.espaco != null || blocos[i - 1].tunes.espaco != null ? 0 : espaco),
              child: BlocoView(blocos[i], key: ValueKey('${blocos[i].id}#$i')),
            ),
        ],
      );
}

/// Caixa de aviso para bloco desconhecido ou com dado faltando.
class AvisoDeBloco extends StatelessWidget {
  const AvisoDeBloco(this.mensagem, {super.key});
  final String mensagem;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    return Moldura(
      borda: c.linha,
      estilo: EstiloBorda.tracejada,
      raio: 12,
      padding: const EdgeInsets.all(12),
      child: Text(mensagem, style: FonteBloco.mono.estilo(tamanho: 13, cor: c.suave)),
    );
  }
}
