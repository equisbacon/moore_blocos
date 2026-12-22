import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show CirculoRascunho;

import '../../comum/arquivos.dart';
import '../../comum/contorno_mao.dart';
import '../../comum/ilustracoes.dart';
import '../../comum/moldura.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class DefImagem extends DefinicaoDeBloco {
  const DefImagem();
  @override
  String get tipo => 'imagem';
  @override
  String get nome => 'Imagem';
  @override
  String get grupo => 'Mídia';
  @override
  String get descricao => 'Ilustração, foto ou SVG. A moldura muda o tom: polaroid para memória, fita para colagem, antiga para história.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('arquivo', TipoDeCampo.asset, nota: 'id do arquivo enviado, URL, data: ou personagem (moore-feliz)'),
        ParametroDeBloco('svg', TipoDeCampo.qualquer, nota: 'ilustração do catálogo, [nome, variante]'),
        ParametroDeBloco('estilo', TipoDeCampo.opcao, padrao: 'redonda', opcoes: ['redonda', 'arredondada', 'circulo', 'polaroid', 'fita', 'antiga', 'recorte', 'nenhum'], nota: 'arredondada = redonda'),
        ParametroDeBloco('legenda', TipoDeCampo.textoRico),
        ParametroDeBloco('largura', TipoDeCampo.medida, padrao: '100%'),
        ParametroDeBloco('alt', TipoDeCampo.texto, nota: 'descrição para leitor de tela'),
        ParametroDeBloco('proporcao', TipoDeCampo.numero, nota: 'largura / altura do espaço reservado enquanto carrega'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) {
    final svg = b['svg'];
    return Imagem(
      arquivo: lerTexto(b['arquivo'] ?? b['foto'] ?? b['url']),
      svg: svg,
      estilo: lerTexto(b['estilo']) ?? 'redonda',
      legenda: lerTexto(b['legenda']),
      largura: Medida.ler(b['largura']),
      alt: lerTexto(b['alt']),
      proporcao: lerNumero(b['proporcao']),
      semente: sementeDe(b.id),
    );
  }
}

class Imagem extends StatelessWidget {
  const Imagem({super.key, this.arquivo, this.svg, this.estilo = 'redonda', this.legenda, this.largura, this.alt, this.proporcao, this.semente = 1});

  final String? arquivo;

  /// Nome de uma ilustração do catálogo (ainda sem desenho no pacote:
  /// aparece o espaço reservado com o nome).
  final Object? svg;
  final String estilo;
  final String? legenda;
  final Medida? largura;
  final String? alt;
  final double? proporcao;
  final int semente;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final mao = TracoDoBloco.de(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final nomeSvg = svg is List && (svg as List).isNotEmpty ? '${(svg as List).first}' : (svg is String ? svg as String : null);
    final ilustracao = arquivo == null ? ilustracaoDoCatalogo(svg) : null;
    final img = ilustracao != null ? null : imagemDe(context, arquivo ?? (nomeSvg == null ? null : 'svg:$nomeSvg'));
    Widget foto = ilustracao ??
        (img == null
        ? ImagemReservada(nome: nomeSvg ?? arquivo ?? 'imagem', proporcao: proporcao ?? (estilo == 'circulo' ? 1 : 4 / 3))
        : Image(
            image: img,
            fit: estilo == 'circulo' ? BoxFit.cover : BoxFit.fitWidth,
            semanticLabel: alt ?? legenda,
            errorBuilder: (context, e, s) => ImagemReservada(nome: arquivo ?? 'imagem', proporcao: proporcao ?? 4 / 3),
          ));
    if (estilo == 'circulo') foto = AspectRatio(aspectRatio: 1, child: foto);
    if (estilo == 'antiga') foto = ColorFiltered(colorFilter: filtroSepia, child: foto);

    final legendaPolaroid = estilo == 'polaroid' && legenda != null;
    Widget quadro;
    switch (estilo) {
      case 'circulo':
        final recorte = ClipOval(child: foto);
        quadro = mao
            ? CirculoRascunho(cor: c.roxo, traco: 4, semente: semente, child: Padding(padding: const EdgeInsets.all(3), child: recorte))
            : DecoratedBox(
                decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: c.roxo, width: 5)),
                child: Padding(padding: const EdgeInsets.all(1), child: recorte),
              );
      case 'polaroid':
        quadro = Transform.rotate(
          angle: -2.5 * math.pi / 180,
          child: Container(
            padding: EdgeInsets.fromLTRB(12, 12, 12, legendaPolaroid ? 8 : 52),
            decoration: const BoxDecoration(
              color: Color(0xFFFFFFFF),
              boxShadow: [BoxShadow(color: Color(0x2E000000), blurRadius: 16, offset: Offset(0, 6))],
            ),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              foto,
              if (legendaPolaroid)
                SizedBox(
                  height: 44,
                  child: Center(child: TextoRico(legenda, alinhar: TextAlign.center, estilo: FonteBloco.caneta.estilo(tamanho: 24 / 1.25 * corpo / 17, cor: const Color(0xFF333333)))),
                ),
            ]),
          ),
        );
      case 'fita':
        quadro = Stack(clipBehavior: Clip.none, children: [
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0xFFFFFFFF), width: 8),
              boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 10, offset: Offset(0, 4))],
            ),
            child: foto,
          ),
          const Positioned(top: -14, left: 0, right: 0, child: Center(child: FitaAdesiva(largura: 90, altura: 26, giro: -4))),
        ]);
      case 'antiga':
        quadro = Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFFC9A86A),
            border: Border.all(color: const Color(0xFF6B4A1A), width: 6),
          ),
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(border: Border.all(color: const Color(0xFFE8D3A2), width: 2)),
            child: foto,
          ),
        );
      case 'recorte':
        // Sombra com o formato do recorte (a própria imagem, escurecida).
        quadro = Stack(children: [
          Positioned.fill(
            child: Transform.translate(
              offset: const Offset(3, 4),
              child: ColorFiltered(colorFilter: const ColorFilter.mode(Color(0x33000000), BlendMode.srcIn), child: foto),
            ),
          ),
          foto,
        ]);
      case 'nenhum':
        quadro = foto;
      default:
        quadro = ClipRRect(borderRadius: BorderRadius.circular(22), child: foto);
        if (mao) {
          quadro = Stack(children: [
            quadro,
            Positioned.fill(child: ContornoMao(cor: c.linha, raio: 22, traco: 2, semente: semente)),
          ]);
        }
    }
    final l = largura;
    Widget w = LayoutBuilder(builder: (context, k) {
      final total = k.maxWidth.isFinite ? k.maxWidth : 360.0;
      return Center(child: SizedBox(width: l == null ? total : math.min(total, l.emPx(total)), child: quadro));
    });
    if (legenda != null && !legendaPolaroid) {
      w = Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        w,
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: TextoRico(legenda, alinhar: TextAlign.center, estilo: TextStyle(fontSize: corpo * 14 / 17, color: c.suave)),
        ),
      ]);
    }
    return w;
  }
}

/// Quadro no lugar de uma ilustração que o app ainda não resolveu.
class ImagemReservada extends StatelessWidget {
  const ImagemReservada({super.key, required this.nome, required this.proporcao});
  final String nome;
  final double proporcao;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    return AspectRatio(
      aspectRatio: proporcao,
      child: Moldura(
        fundo: c.narracao,
        rascunho: false,
        raio: 0,
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Text('ilustração: $nome', textAlign: TextAlign.center, style: FonteBloco.mono.estilo(tamanho: 12, cor: c.suave)),
          ),
        ),
      ),
    );
  }
}
