import 'package:flutter/widgets.dart';

import '../../comum/arquivos.dart';
import '../../comum/moldura.dart';
import '../../modelo/bloco.dart';
import '../../modelo/valores.dart';
import '../../registro/definicao.dart';
import '../../tema/cores_blocos.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';
import '../../texto/texto_rico.dart';
import 'carta_colecionavel.dart';

class DefBiografia extends DefinicaoDeBloco {
  const DefBiografia();
  @override
  String get tipo => 'biografia';
  @override
  String get nome => 'Mini biografia';
  @override
  String get grupo => 'Destaques';
  @override
  String get descricao => 'Cartão sobre uma pessoa (real ou personagem). Sem idolatria: fatos, manias e erros entram junto com as descobertas.';
  @override
  List<ParametroDeBloco> get parametros => const [
        ParametroDeBloco('nome', TipoDeCampo.texto, obrigatorio: true),
        ParametroDeBloco('foto', TipoDeCampo.asset, nota: 'ilustração ou foto; sem imagem aparece a inicial'),
        ParametroDeBloco('datas', TipoDeCampo.texto),
        ParametroDeBloco('texto', TipoDeCampo.textoRico),
        ParametroDeBloco('estilo', TipoDeCampo.opcao, padrao: 'cartao', opcoes: ['cartao', 'perfil', 'carta'], nota: 'perfil imita rede social; carta imita card colecionável'),
        ParametroDeBloco('fatos', TipoDeCampo.lista, nota: 'texto[]; só no cartão'),
        ParametroDeBloco('usuario', TipoDeCampo.texto, nota: 'só no perfil'),
        ParametroDeBloco('numeros', TipoDeCampo.lista, nota: '[valor, rótulo][]; só no perfil'),
        ParametroDeBloco('atributos', TipoDeCampo.lista, nota: '[nome, 0–100][]; só na carta'),
        ParametroDeBloco('raridade', TipoDeCampo.texto, padrao: 'rara', nota: 'comum | rara | épica | lendária; só na carta'),
      ];

  @override
  Widget construir(BuildContext context, Bloco b) => Biografia(
        nome: lerTexto(b['nome']) ?? '',
        foto: lerTexto(b['foto']),
        datas: lerTexto(b['datas']),
        texto: lerTexto(b['texto']),
        estilo: lerTexto(b['estilo']) ?? 'cartao',
        fatos: [for (final f in lerLista(b['fatos'])) lerTexto(f) ?? ''],
        usuario: lerTexto(b['usuario']),
        numeros: [
          for (final n in lerLista(b['numeros']))
            if (lerLista(n).length >= 2) (lerTexto(lerLista(n)[0]) ?? '', lerTexto(lerLista(n)[1]) ?? ''),
        ],
        atributos: [
          for (final n in lerLista(b['atributos']))
            if (lerLista(n).length >= 2) (lerTexto(lerLista(n)[0]) ?? '', (lerNumero(lerLista(n)[1]) ?? 0).clamp(0, 100).toDouble()),
        ],
        raridade: lerTexto(b['raridade']) ?? 'rara',
        semente: sementeDe(b.id),
      );
}

class Biografia extends StatelessWidget {
  const Biografia({
    super.key,
    required this.nome,
    this.foto,
    this.datas,
    this.texto,
    this.estilo = 'cartao',
    this.fatos = const [],
    this.usuario,
    this.numeros = const [],
    this.atributos = const [],
    this.raridade = 'rara',
    this.semente = 1,
  });

  final String nome;
  final String? foto, datas, texto, usuario;
  final String estilo, raridade;
  final List<String> fatos;
  final List<(String, String)> numeros;
  final List<(String, double)> atributos;
  final int semente;

  Widget _foto(BuildContext context, CoresBlocos c, double tam, {bool redonda = true}) {
    final img = imagemDe(context, foto);
    final raio = BorderRadius.circular(redonda ? tam : 14);
    return Container(
      width: tam,
      height: tam,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.roxo.withValues(alpha: .18),
        borderRadius: raio,
        image: img == null ? null : DecorationImage(image: img, fit: BoxFit.cover),
      ),
      child: img == null
          ? Text(nome.isEmpty ? '?' : nome.characters.first.toUpperCase(), style: FonteBloco.titulo.estilo(tamanho: tam * .45, cor: c.roxoTexto, peso: FontWeight.w700))
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final corpo = DefaultTextStyle.of(context).style.fontSize ?? 17;
    final tNome = FonteBloco.titulo.estilo(tamanho: corpo * 1.3, cor: c.tinta, peso: FontWeight.w700);
    final suave = TextStyle(fontSize: corpo * .85, color: c.suave);
    switch (estilo) {
      case 'perfil':
        return Moldura(
          fundo: c.cartao,
          borda: c.linha,
          raio: 16,
          semente: semente,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Container(height: 64, decoration: BoxDecoration(color: c.roxo.withValues(alpha: .35), borderRadius: const BorderRadius.vertical(top: Radius.circular(14)))),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Transform.translate(
                  offset: const Offset(0, -28),
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(color: c.cartao, shape: BoxShape.circle),
                    child: _foto(context, c, 68),
                  ),
                ),
                Transform.translate(
                  offset: const Offset(0, -18),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(nome, style: tNome),
                    if (usuario != null) Text(usuario!, style: suave),
                    if (texto != null) Padding(padding: const EdgeInsets.only(top: 8), child: TextoRico(texto!)),
                    if (numeros.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Wrap(spacing: 22, runSpacing: 6, children: [
                          for (final n in numeros)
                            Row(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.baseline, textBaseline: TextBaseline.alphabetic, children: [
                              Text(n.$1, style: FonteBloco.titulo.estilo(tamanho: corpo, cor: c.tinta, peso: FontWeight.w700)),
                              const SizedBox(width: 4),
                              Text(n.$2, style: suave),
                            ]),
                        ]),
                      ),
                  ]),
                ),
              ]),
            ),
          ]),
        );
      case 'carta':
        return CartaColecionavel(
          cores: c,
          nome: nome,
          raridade: RaridadeDaCarta.de(raridade),
          arte: imagemDe(context, foto),
          inicial: nome.isEmpty ? '?' : nome.characters.first.toUpperCase(),
          datas: datas,
          texto: texto,
          atributos: atributos,
        );
      default:
        return Moldura(
          fundo: c.cartao,
          borda: c.linha,
          raio: 16,
          semente: semente,
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              _foto(context, c, 72),
              const SizedBox(width: 14),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(nome, style: tNome),
                  if (datas != null) Text(datas!, style: suave),
                ]),
              ),
            ]),
            if (texto != null) Padding(padding: const EdgeInsets.only(top: 12), child: TextoRico(texto!)),
            if (fatos.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Wrap(spacing: 8, runSpacing: 8, children: [
                  for (final f in fatos)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                      decoration: BoxDecoration(color: c.roxo.withValues(alpha: .14), borderRadius: BorderRadius.circular(14)),
                      child: Text(f, style: TextStyle(fontSize: corpo * .85, color: c.roxoTexto, fontWeight: FontWeight.w600)),
                    ),
                ]),
              ),
          ]),
        );
    }
  }
}
