import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../comum/moldura.dart';
import '../../comum/personagens.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/cores_blocos.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';

class DefAnotacao extends DefinicaoDeBloco {
  const DefAnotacao();
  @override
  String get tipo => 'anotacao';
  @override
  String get nome => 'Anotação';
  @override
  String get grupo => 'Destaques';
  @override
  String get descricao => 'Caixa de destaque. Info, dica, atenção e erro são avisos; post-it, caderno, Moore, fita e rasgado têm cara de bilhete.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('estilo', TipoDeCampo.opcao, padrao: 'info', opcoes: ['info', 'dica', 'atencao', 'erro', 'postit', 'caderno', 'moore', 'fita', 'rasgado']),
        ParametroDeBloco('titulo', TipoDeCampo.textoRico, nota: 'padrão por estilo (Saiba mais, Dica, Atenção, Erro comum)'),
        ParametroDeBloco('texto', TipoDeCampo.textoRico, obrigatorio: true),
        ParametroDeBloco('cor', TipoDeCampo.opcao, padrao: 'amarelo', opcoes: ['amarelo', 'rosa', 'verde', 'azul'], nota: 'post-it e rasgado'),
        ParametroDeBloco('expressao', TipoDeCampo.texto, padrao: 'feliz', nota: 'estilo moore: feliz, desconfiado, surpreso, dormindo, bravo, planejando, preocupado, tedio, fome'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => Anotacao(
        estilo: lerTexto(b['estilo']) ?? 'info',
        titulo: lerTexto(b['titulo']),
        texto: lerTexto(b['texto']) ?? '',
        cor: lerTexto(b['cor']) ?? 'amarelo',
        expressao: lerTexto(b['expressao']),
        semente: sementeDe(b.id),
      );
}

class Anotacao extends StatelessWidget {
  const Anotacao({super.key, this.estilo = 'info', this.titulo, required this.texto, this.cor = 'amarelo', this.expressao, this.semente = 1});

  final String estilo;
  final String? titulo;
  final String texto;
  final String cor;
  final String? expressao;
  final int semente;

  static const _titulos = {'info': 'Saiba mais', 'dica': 'Dica', 'atencao': 'Atenção', 'erro': 'Erro comum'};
  static const _icones = {'info': 'i', 'dica': '✓', 'atencao': '!', 'erro': '✕'};

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    switch (estilo) {
      case 'postit':
        return _postit(c, corpo);
      case 'caderno':
        return _caderno(corpo);
      case 'moore':
        return _moore(c, corpo);
      case 'fita':
        return _fita(c);
      case 'rasgado':
        return _rasgado(corpo);
    }
    final (fundo, icone) = switch (estilo) {
      'dica' => (c.ok, const Color(0xFF1FA463)),
      'atencao' => (c.atencao, const Color(0xFFC98A00)),
      'erro' => (c.ruim, c.vermelho),
      _ => (c.narracao, c.roxo),
    };
    final t = titulo ?? _titulos[estilo] ?? _titulos['info']!;
    return Moldura(
      fundo: fundo,
      raio: 14,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      semente: semente,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Row(children: [
            Container(
              width: 24,
              height: 24,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: icone, shape: BoxShape.circle),
              child: Text(_icones[estilo] ?? 'i', style: FonteBloco.titulo.estilo(tamanho: 14, cor: const Color(0xFFFFFFFF), peso: FontWeight.w700, altura: 1)),
            ),
            const SizedBox(width: 8),
            Expanded(child: TextoRico(t, estilo: const TextStyle(fontWeight: FontWeight.w700))),
          ]),
        ),
        TextoRico(texto),
      ]),
    );
  }

  Color _papel(String cor) => switch (cor) {
        'rosa' => const Color(0xFFFFC6D9),
        'verde' => const Color(0xFFB8F5CE),
        'azul' => const Color(0xFFCFE3FF),
        _ => const Color(0xFFFFF07A),
      };

  Widget _postit(CoresBlocos c, double corpo) {
    final e = FonteBloco.postit.estilo(tamanho: corpo * 22 / 17 / 1.2, cor: const Color(0xFF2B2208));
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 320),
        child: Transform.rotate(
          angle: -1.6 * math.pi / 180,
          child: Stack(clipBehavior: Clip.none, children: [
            Container(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
              decoration: BoxDecoration(
                color: _papel(cor),
                borderRadius: BorderRadius.circular(2),
                boxShadow: const [BoxShadow(color: Color(0x2E000000), blurRadius: 12, offset: Offset(0, 5))],
              ),
              child: DefaultTextStyle.merge(style: e, child: TextoRico(texto, estilo: e)),
            ),
            const Positioned(top: -10, left: 0, right: 0, child: Center(child: FitaAdesiva(largura: 64, altura: 20, giro: 3, cor: Color(0x8CFFFFFF)))),
          ]),
        ),
      ),
    );
  }

  Widget _caderno(double corpo) {
    final e = FonteBloco.caneta.estilo(tamanho: corpo * 22 / 17 / 1.25, cor: const Color(0xFF203040), altura: 30 / (corpo * 22 / 17));
    return CustomPaint(
      painter: const _FolhaDeCaderno(),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(44, 8, 16, 8),
        child: DefaultTextStyle.merge(style: e, child: TextoRico(texto, estilo: e)),
      ),
    );
  }

  Widget _moore(CoresBlocos c, double corpo) {
    final e = FonteBloco.fala.estilo(tamanho: corpo * 21 / 17 / 1.24, cor: const Color(0xFF1B2B20), altura: 1.3);
    return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      ImagemDoPersonagem(quem: 'moore', expressao: expressao, largura: 70),
      const SizedBox(width: 12),
      Expanded(
        child: Moldura(
          fundo: c.moore,
          borda: const Color(0xFF222222),
          larguraBorda: 2.5,
          raio: 22,
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
          semente: semente,
          child: DefaultTextStyle.merge(style: e, child: TextoRico(texto, estilo: e)),
        ),
      ),
    ]);
  }

  Widget _fita(CoresBlocos c) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Stack(clipBehavior: Clip.none, children: [
          Moldura(
            fundo: c.cartao,
            borda: c.linha,
            raio: 4,
            sombraColada: true,
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            semente: semente,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              if (titulo != null) Padding(padding: const EdgeInsets.only(bottom: 4), child: TextoRico(titulo, estilo: const TextStyle(fontWeight: FontWeight.w700))),
              TextoRico(texto),
            ]),
          ),
          const Positioned(top: -12, left: -12, child: FitaAdesiva(giro: -24)),
          const Positioned(top: -12, right: -12, child: FitaAdesiva(giro: 24)),
        ]),
      );

  Widget _rasgado(double corpo) => ClipPath(
        clipper: _Rasgado(semente),
        child: Container(
          color: _papel(cor),
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 20),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: Color(0xFF2B2208)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              if (titulo != null) Padding(padding: const EdgeInsets.only(bottom: 4), child: TextoRico(titulo, estilo: const TextStyle(fontWeight: FontWeight.w700))),
              TextoRico(texto),
            ]),
          ),
        ),
      );
}

/// Folha de caderno: pauta azul a cada 30 px e margem vermelha.
class _FolhaDeCaderno extends CustomPainter {
  const _FolhaDeCaderno();
  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(4));
    canvas.drawRRect(r.shift(const Offset(0, 2)), Paint()
      ..color = const Color(0x1F000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3));
    canvas.drawRRect(r, Paint()..color = const Color(0xFFFDFCF4));
    final azul = Paint()..color = const Color(0xFF9CC3E8);
    for (var y = 8.0 + 24; y < size.height; y += 30) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 1), azul);
    }
    canvas.drawRect(Rect.fromLTWH(32, 0, 2, size.height), Paint()..color = const Color(0xFFF08A8A));
  }

  @override
  bool shouldRepaint(_FolhaDeCaderno o) => false;
}

/// Borda de papel rasgado em cima e embaixo, sempre igual para o mesmo bloco.
class _Rasgado extends CustomClipper<Path> {
  _Rasgado(this.semente);
  final int semente;

  @override
  Path getClip(Size size) {
    var r = semente * 9301 % 233280;
    double rnd() {
      r = (r * 9301 + 49297) % 233280;
      return r / 233280;
    }

    const n = 28, amp = 7.0;
    final p = Path()..moveTo(0, rnd() * amp);
    for (var i = 1; i <= n; i++) {
      p.lineTo(size.width * i / n, rnd() * amp);
    }
    for (var i = n; i >= 0; i--) {
      p.lineTo(size.width * i / n, size.height - rnd() * amp);
    }
    return p..close();
  }

  @override
  bool shouldReclip(_Rasgado o) => o.semente != semente;
}
