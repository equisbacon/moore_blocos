import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart' show pacoteMotor;

import '../../comum/personagens.dart';
import '../../tema/cores_blocos.dart';
import '../../tema/fontes.dart';
import '../../tema/tema_blocos.dart';

/// Quem aparece nas redes, no chat e nas notificações (as chaves do catálogo).
class PessoaDoCatalogo {
  const PessoaDoCatalogo(this.chave, this.nome, this.usuario, {this.verificado = false, this.indice = 0});
  final String chave, nome, usuario;
  final bool verificado;

  /// Posição na lista do catálogo: escolhe a cor do nome nos grupos.
  final int indice;
}

const _pessoas = <String, PessoaDoCatalogo>{
  'fernanda': PessoaDoCatalogo('fernanda', 'Fernanda', '@fe.ruiva', indice: 0),
  'matheus': PessoaDoCatalogo('matheus', 'Matheus', '@matheus.sla', indice: 1),
  'moore': PessoaDoCatalogo('moore', 'Moore', '@moore', verificado: true, indice: 2),
  'teo': PessoaDoCatalogo('teo', 'Téo', '@teo.pergunta', indice: 3),
  'antonio': PessoaDoCatalogo('antonio', 'Seu Antônio', '@antonio.1952', indice: 4),
  'ivone': PessoaDoCatalogo('ivone', 'Dona Ivone', '@sindica.ivone', indice: 5),
  'geraldo': PessoaDoCatalogo('geraldo', 'Tio Geraldo', '@geraldo.zap', indice: 6),
  'newton': PessoaDoCatalogo('newton', 'Isaac Newton', '@isaac1643', indice: 7),
};

/// Pessoa pela chave do catálogo; o que não existe vira nome livre.
PessoaDoCatalogo pessoaDe(String? quem) {
  final k = (quem ?? '').trim();
  final achada = _pessoas[k.toLowerCase()];
  if (achada != null) return achada;
  final nome = k.isEmpty ? 'Alguém' : k[0].toUpperCase() + k.substring(1);
  return PessoaDoCatalogo(k, nome, '@${k.isEmpty ? 'alguem' : k.toLowerCase().replaceAll(' ', '.')}', indice: k.hashCode.abs() % 5);
}

/// Cores do nome de quem fala nos grupos de chat (as mesmas do catálogo).
const coresDosNomes = [Color(0xFFC0392B), Color(0xFF1F6FB2), Color(0xFF7A3FD1), Color(0xFF127A43), Color(0xFFB35C00)];

/// Foto redonda: cabeça do personagem (PNG do motor), coadjuvante desenhado
/// ou, para nomes livres, a inicial.
class AvatarDePessoa extends StatelessWidget {
  const AvatarDePessoa(this.quem, {super.key, this.tamanho = 44, this.anel});
  final String? quem;
  final double tamanho;

  /// Cor do anel (a foto do Insta leva um).
  final Color? anel;

  @override
  Widget build(BuildContext context) {
    final c = TemaBlocos.coresDe(context);
    final p = pessoaDe(quem);
    final foto = _foto(c, p);
    final disco = ClipOval(child: SizedBox(width: tamanho, height: tamanho, child: foto));
    if (anel == null) return Semantics(label: p.nome, image: true, child: disco);
    return Semantics(
      label: p.nome,
      image: true,
      child: Container(
        width: tamanho + 8,
        height: tamanho + 8,
        alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: anel!, width: 2)),
        child: disco,
      ),
    );
  }

  Widget _foto(CoresBlocos c, PessoaDoCatalogo p) {
    switch (p.chave) {
      case 'fernanda':
        return _cabeca(c.fernanda, arquivoDoPersonagem('fernanda', 'normal'));
      case 'matheus':
        return _cabeca(c.matheus, arquivoDoPersonagem('matheus', 'normal'));
      case 'moore':
        return _cabeca(c.moore, arquivoDoPersonagem('moore', 'feliz'));
      case 'teo' || 'antonio' || 'ivone' || 'geraldo' || 'newton':
        return DecoratedBox(
          decoration: BoxDecoration(color: c.narracao),
          child: Image.asset('assets/personagens/avatares/${p.chave}.webp', package: pacoteBlocos, fit: BoxFit.cover, alignment: Alignment.topCenter, errorBuilder: (_, _, _) => _inicial(c, p)),
        );
    }
    return _inicial(c, p);
  }

  Widget _cabeca(Color fundo, String? arquivo) => DecoratedBox(
        decoration: BoxDecoration(color: fundo),
        child: arquivo == null ? const SizedBox.shrink() : Image.asset(arquivo, package: pacoteMotor, fit: BoxFit.cover, alignment: Alignment.topCenter),
      );

  Widget _inicial(CoresBlocos c, PessoaDoCatalogo p) => Container(
        color: coresDosNomes[p.indice % coresDosNomes.length].withValues(alpha: .85),
        alignment: Alignment.center,
        child: Text(p.nome.isEmpty ? '?' : p.nome[0].toUpperCase(), style: FonteBloco.rede.estilo(tamanho: tamanho * .42, cor: const Color(0xFFFFFFFF), peso: FontWeight.w700)),
      );
}
