import 'package:flutter/painting.dart';
import 'package:moore_motor/moore_motor.dart' show pacoteMotor;

/// Nome do pacote, para as fontes que vêm daqui.
const pacoteBlocos = 'moore_blocos';

/// Uma família de fonte com o pacote de onde vem e o ajuste de tamanho
/// para parecer do mesmo corpo que a fonte de leitura.
class FonteBloco {
  const FonteBloco(this.familia, {this.pacote, this.escala = 1, this.altura});

  final String familia;
  final String? pacote;
  final double escala;
  final double? altura;

  /// Títulos (decisão de 2026-12-17: Josefin Sans só em títulos).
  static const titulo = FonteBloco('Josefin Sans', pacote: pacoteBlocos);

  /// Texto corrido. Nunito vem do moore_motor.
  static const leitura = FonteBloco('Nunito', pacote: pacoteMotor, altura: 1.55);

  /// Letra de mão legível (`fonte: mao`, LaTeX à mão, caderno).
  static const mao = FonteBloco('Kalam', pacote: pacoteMotor, altura: 1.45);

  /// Caneta solta: listas à mão, caderno pautado, legenda de polaroid.
  static const caneta = FonteBloco('Caveat', pacote: pacoteMotor, escala: 1.25, altura: 1.35);

  /// Terminal (`fonte: sistema`, container sistema).
  static const sistema = FonteBloco('VT323', pacote: pacoteMotor, escala: 1.12, altura: 1.3);

  /// Código e `fonte: mono`.
  static const mono = FonteBloco('JetBrains Mono', pacote: pacoteMotor, escala: .92, altura: 1.5);

  /// Falas dos personagens (balões, anotação do Moore).
  static const fala = FonteBloco('Caroni', pacote: pacoteMotor, escala: 1.24, altura: 1.25);

  /// Reserva da Caroni para símbolos que ela não tem.
  static const falaReserva = FonteBloco('Comic Neue', pacote: pacoteBlocos);

  /// Post-it.
  static const postit = FonteBloco('Indie Flower', pacote: pacoteBlocos, escala: 1.2, altura: 1.3);

  /// Títulos estilo giz/HQ e onomatopeias.
  static const hq = FonteBloco('Bangers', pacote: pacoteBlocos);

  /// Serifada para papel velho e citações antigas.
  static const serifa = FonteBloco('Lora', pacote: pacoteMotor, altura: 1.5);

  /// Interface das redes e do chat (Inter).
  static const rede = FonteBloco('Inter', pacote: pacoteBlocos, altura: 1.4);

  /// Recorte de jornal: nome do jornal, manchete e texto.
  static const jornalNome = FonteBloco('UnifrakturMaguntia', pacote: pacoteBlocos);
  static const jornalTitulo = FonteBloco('Playfair Display', pacote: pacoteBlocos, altura: 1.05);
  static const jornalTexto = FonteBloco('EB Garamond', pacote: pacoteBlocos, altura: 1.4);

  /// Livro antigo: títulos em versalete e capitular.
  static const livroTitulo = FonteBloco('IM Fell English SC', pacote: pacoteBlocos, altura: 1.1);

  /// Carta manuscrita (a mesma letra da citação manuscrita do catálogo).
  static const carta = FonteBloco('Homemade Apple', pacote: pacoteBlocos, altura: 1.75);

  /// Código: cabeçalho e linhas do bloco `codigo`.
  static const codigo = FonteBloco('JetBrains Mono', pacote: pacoteBlocos, altura: 1.55);

  /// Fonte pelo nome usado no JSON (`tunes.fonte`, `container.fonte`).
  /// Null em `padrao`, vazio ou nome que não existe.
  static FonteBloco? porNome(String? nome) => switch (nome?.trim().toLowerCase()) {
        'mao' || 'mão' || 'kalam' => mao,
        'caneta' || 'caveat' => caneta,
        'sistema' || 'terminal' || 'vt323' => sistema,
        'mono' || 'codigo' || 'código' => mono,
        'fala' || 'historia' || 'história' || 'caroni' => fala,
        'postit' || 'post-it' => postit,
        'hq' || 'giz' || 'bangers' => hq,
        'serifa' || 'papel' || 'lora' => serifa,
        'titulo' || 'título' || 'josefin' => titulo,
        'leitura' || 'nunito' => leitura,
        _ => null,
      };

  /// Estilo de texto nesta fonte, com o tamanho já corrigido pela escala.
  TextStyle estilo({double tamanho = 17, Color? cor, FontWeight? peso, FontStyle? italico, double? altura}) => TextStyle(
        fontFamily: familia,
        package: pacote,
        fontFamilyFallback: familia == 'Caroni' ? const ['packages/$pacoteBlocos/Comic Neue'] : null,
        fontSize: tamanho * escala,
        height: altura ?? this.altura,
        color: cor,
        fontWeight: peso,
        fontStyle: italico,
      );
}
