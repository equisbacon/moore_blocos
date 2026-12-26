import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show Efeito;

import '../../comum/ilustracoes.dart';
import '../../comum/moldura.dart';
import '../../licao/ambiente.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class PontoDeImagem {
  const PontoDeImagem({required this.x, required this.y, this.titulo = '', this.texto = ''});
  final double x, y;
  final String titulo, texto;

  factory PontoDeImagem.deJson(Map<String, Object?> m) => PontoDeImagem(
        x: (lerNumero(m['x']) ?? 50).clamp(0, 100).toDouble(),
        y: (lerNumero(m['y']) ?? 50).clamp(0, 100).toDouble(),
        titulo: lerTexto(m['titulo']) ?? '',
        texto: lerTexto(m['texto']) ?? '',
      );
}

class DefHotspots extends DefinicaoDeBloco {
  const DefHotspots();
  @override
  String get tipo => 'hotspots';
  @override
  String get nome => 'Imagem com pontos';
  @override
  String get grupo => 'Mídia';
  @override
  String get descricao => 'Imagem com pontos numerados; cada um abre um texto.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('imagem', TipoDeCampo.asset),
        ParametroDeBloco('svg', TipoDeCampo.qualquer, nota: 'ilustração do catálogo'),
        ParametroDeBloco('pontos', TipoDeCampo.lista, obrigatorio: true, nota: '{x %, y %, titulo, texto}[]'),
        ParametroDeBloco('instrucao', TipoDeCampo.texto),
        ParametroDeBloco('exibir', TipoDeCampo.opcao, padrao: 'abaixo', opcoes: ['abaixo', 'flutuante'], nota: 'flutuante abre o texto em cima do ponto'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => ImagemComPontos(
        imagem: b['svg'] ?? b['imagem'],
        pontos: [for (final p in lerLista(b['pontos'])) PontoDeImagem.deJson(lerMapa(p))],
        instrucao: lerTexto(b['instrucao']),
        flutuante: lerTexto(b['exibir']) == 'flutuante',
        semente: sementeDe(b.id),
      );
}

class ImagemComPontos extends StatefulWidget {
  const ImagemComPontos({super.key, required this.imagem, required this.pontos, this.instrucao, this.flutuante = false, this.semente = 1});
  final Object? imagem;
  final List<PontoDeImagem> pontos;
  final String? instrucao;
  final bool flutuante;
  final int semente;

  @override
  State<ImagemComPontos> createState() => _ImagemComPontosState();
}

class _ImagemComPontosState extends State<ImagemComPontos> {
  int? _sel;

  void _toque(int i) {
    AmbienteDaLicao.tocar(context, Efeito.pegar);
    setState(() => _sel = _sel == i ? null : i);
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final sel = _sel == null || _sel! >= widget.pontos.length ? null : widget.pontos[_sel!];
    final imagem = imagemOuIlustracao(context, widget.imagem, proporcao: 3 / 2);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (widget.instrucao != null && widget.instrucao!.isNotEmpty)
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: TextoRico(widget.instrucao, estilo: FonteBloco.mao.estilo(tamanho: corpo * .88, cor: c.suave)),
        ),
      Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Stack(clipBehavior: Clip.none, children: [
            imagem,
            Positioned.fill(
              child: LayoutBuilder(builder: (context, caixa) {
                final w = caixa.maxWidth, h = caixa.maxHeight;
                return Stack(clipBehavior: Clip.none, children: [
                  GestureDetector(behavior: HitTestBehavior.translucent, onTap: () => setState(() => _sel = null)),
                  for (var i = 0; i < widget.pontos.length; i++)
                    Positioned(
                      left: widget.pontos[i].x / 100 * w - 17,
                      top: widget.pontos[i].y / 100 * h - 17,
                      child: _Bolinha(numero: i + 1, titulo: widget.pontos[i].titulo, ativa: _sel == i, aoTocar: () => _toque(i)),
                    ),
                  if (widget.flutuante && sel != null) _balao(sel, w, h, corpo),
                ]);
              }),
            ),
          ]),
        ),
      ),
      if (!widget.flutuante)
        AnimatedSize(
          duration: const Duration(milliseconds: 180),
          alignment: Alignment.topCenter,
          child: sel == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Moldura(
                    fundo: c.cartao,
                    borda: c.roxo,
                    raio: 12,
                    semente: widget.semente,
                    padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
                      Text(sel.titulo, style: FonteBloco.titulo.estilo(tamanho: corpo, cor: c.roxoTexto, peso: FontWeight.w700)),
                      const SizedBox(height: 2),
                      TextoRico(sel.texto, estilo: FonteBloco.leitura.estilo(tamanho: corpo * .94, cor: c.tinta)),
                    ]),
                  ),
                ),
        ),
    ]);
  }

  Widget _balao(PontoDeImagem p, double w, double h, double corpo) {
    final c = TemaBlocos.coresDe(context);
    const largura = 210.0;
    final x = (p.x / 100 * w - largura / 2).clamp(0.0, math.max(0.0, w - largura)).toDouble();
    final emBaixo = p.y < 45;
    final conteudo = GestureDetector(
      onTap: () => setState(() => _sel = null),
      child: Container(
        width: largura,
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
        decoration: BoxDecoration(
          color: c.cartao,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.roxo, width: 2),
          boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 10, offset: Offset(0, 4))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
          Text(p.titulo, style: FonteBloco.titulo.estilo(tamanho: corpo * .9, cor: c.roxoTexto, peso: FontWeight.w700)),
          TextoRico(p.texto, estilo: FonteBloco.leitura.estilo(tamanho: corpo * .84, cor: c.tinta)),
        ]),
      ),
    );
    return Positioned(
      left: x,
      top: emBaixo ? p.y / 100 * h + 22 : null,
      bottom: emBaixo ? null : h - p.y / 100 * h + 22,
      child: conteudo,
    );
  }
}

class _Bolinha extends StatelessWidget {
  const _Bolinha({required this.numero, required this.titulo, required this.ativa, required this.aoTocar});
  final int numero;
  final String titulo;
  final bool ativa;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    return Semantics(
      button: true,
      selected: ativa,
      label: titulo.isEmpty ? 'ponto $numero' : titulo,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: aoTocar,
        child: SizedBox(
          width: 34,
          height: 34,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 140),
              width: ativa ? 32 : 28,
              height: ativa ? 32 : 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ativa ? c.amarelo : c.roxo,
                border: Border.all(color: const Color(0xFFFFFFFF), width: 2.4),
                boxShadow: const [BoxShadow(color: Color(0x4D000000), blurRadius: 5, offset: Offset(0, 2))],
              ),
              alignment: Alignment.center,
              child: Text('$numero', style: FonteBloco.titulo.estilo(tamanho: 14, cor: ativa ? const Color(0xFF222222) : const Color(0xFFFFFFFF), peso: FontWeight.w700, altura: 1)),
            ),
          ),
        ),
      ),
    );
  }
}
