import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart';

import '../registro/registro.dart';
import 'estado.dart';

/// Converte o id de um arquivo do JSON (`arquivo`, `foto`, `imagem`) numa
/// imagem. O app resolve os ids dos uploads; null mostra o espaço reservado.
typedef ResolvedorDeArquivos = ImageProvider? Function(String id);

/// Página web que a lição pede para mostrar: o HTML do bloco `html`
/// (isolado, com script liberado) ou o endereço do bloco `incorporar`.
class PaginaIncorporada {
  const PaginaIncorporada({required this.altura, this.titulo, this.html, this.js, this.url, this.arquivo, this.aoResultado});

  final double altura;
  final String? titulo;

  /// Marcação e script do bloco `html`.
  final String? html, js;

  /// Endereço de `incorporar`, ou `url` do bloco `html` que aponta para uma página pronta.
  final String? url;

  /// Id de arquivo enviado (bloco `html` com `arquivo`); o app resolve.
  final String? arquivo;

  /// O conteúdo avisa que o aluno acertou ou errou (no navegador:
  /// `parent.postMessage({moore: 'resultado', correto: true}, '*')`).
  final void Function(bool correto)? aoResultado;
}

/// Mostra uma [PaginaIncorporada]. O pacote não traz WebView: o app liga o
/// que usa (WebView no celular, iframe na web). Sem isto os blocos `html` e
/// `incorporar` mostram um quadro tracejado que descreve o conteúdo.
typedef ConstrutorDeWeb = Widget Function(BuildContext context, PaginaIncorporada pagina);

/// Termo da wiki da lição.
class TermoWiki {
  const TermoWiki({required this.id, required this.titulo, required this.texto});
  final String id, titulo, texto;
}

/// Tudo o que os blocos de uma lição compartilham: registro de blocos e
/// de motores, sons, estado, arquivos e wiki.
class AmbienteDaLicao extends InheritedWidget {
  AmbienteDaLicao({
    super.key,
    required this.registro,
    RegistroDeMotores? motores,
    this.sons,
    EstadoDaLicao? estado,
    this.arquivos,
    this.termos = const {},
    this.aoAbrirTermo,
    this.construtorDeWeb,
    required super.child,
  })  : motores = motores ?? registroPadrao(),
        estado = estado ?? EstadoDaLicao();

  final RegistroDeBlocos registro;
  final RegistroDeMotores motores;

  /// Sons do motor. Null deixa os blocos mudos.
  final Sons? sons;
  final EstadoDaLicao estado;
  final ResolvedorDeArquivos? arquivos;

  /// Termos da wiki por id (`<a data-wiki="raio">`).
  final Map<String, TermoWiki> termos;

  /// O app abre a janela da wiki do jeito dele; sem isto, os blocos
  /// mostram um balão com o texto do termo.
  final void Function(BuildContext context, String termo)? aoAbrirTermo;

  /// Como o app mostra páginas web (blocos `html` e `incorporar`).
  final ConstrutorDeWeb? construtorDeWeb;

  static AmbienteDaLicao? maybeDe(BuildContext context) => context.dependOnInheritedWidgetOfExactType<AmbienteDaLicao>();

  static AmbienteDaLicao de(BuildContext context) {
    final a = maybeDe(context);
    assert(a != null, 'Ponha um AmbienteDaLicao acima dos blocos.');
    return a!;
  }

  /// Toca um efeito, se houver sons.
  static void tocar(BuildContext context, Efeito e) => maybeDe(context)?.sons?.tocar(e);

  @override
  bool updateShouldNotify(AmbienteDaLicao old) =>
      registro != old.registro || motores != old.motores || sons != old.sons || estado != old.estado || termos != old.termos || arquivos != old.arquivos || construtorDeWeb != old.construtorDeWeb;
}
