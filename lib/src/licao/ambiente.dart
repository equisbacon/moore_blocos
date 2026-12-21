import 'package:flutter/widgets.dart';
import 'package:moore_motor/moore_motor.dart';

import '../registro/registro.dart';
import 'estado.dart';

/// Converte o id de um arquivo do JSON (`arquivo`, `foto`, `imagem`) numa
/// imagem. O app resolve os ids dos uploads; null mostra o espaço reservado.
typedef ResolvedorDeArquivos = ImageProvider? Function(String id);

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
      registro != old.registro || motores != old.motores || sons != old.sons || estado != old.estado || termos != old.termos || arquivos != old.arquivos;
}
