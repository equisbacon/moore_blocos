import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moore_blocos/moore_blocos.dart';
import 'package:moore_motor/moore_motor.dart' show Sons, registroPadrao, saidaPadrao;

import 'iframe_web.dart';
import 'pagina_blocos.dart';
import 'pagina_licao.dart';
import 'pagina_paginas.dart';

/// Vitrine dos blocos das lições: o "Storybook" do moore_blocos.
///
/// Cada bloco pronto aparece com os exemplos do catálogo, a tabela de
/// parâmetros, o validador e o JSON. Chaves no topo trocam claro/escuro,
/// rascunho/limpo e som. A aba Lição abre as páginas da pizza v2 e a aba
/// Páginas mostra cada tipo de página numa moldura de celular.
void main() => runApp(const Vitrine());

class Vitrine extends StatefulWidget {
  const Vitrine({super.key});
  @override
  State<Vitrine> createState() => _VitrineState();
}

class _VitrineState extends State<Vitrine> {
  final registro = registroDeBlocosPadrao();
  final motores = registroPadrao();
  final sons = Sons(saida: saidaPadrao());
  final estado = EstadoDaLicao();
  bool escuro = false;
  bool rascunho = true;
  int aba = 0;
  Map<String, Object?>? catalogo;
  Licao? pizza;

  @override
  void initState() {
    super.initState();
    _carregar();
    final q = Uri.base.queryParameters;
    escuro = q['tema'] == 'escuro';
    rascunho = q['rascunho'] != '0';
    aba = switch (q['aba']) { 'licao' => 1, 'paginas' => 2, _ => q['pagina'] != null ? 2 : 0 };
  }

  Future<void> _carregar() async {
    final c = jsonDecode(await rootBundle.loadString('assets/catalogo.json')) as Map;
    final p = jsonDecode(await rootBundle.loadString('assets/pizza-escondida-v2.json'));
    setState(() {
      catalogo = c.cast<String, Object?>();
      pizza = Licao.deJson(p);
    });
  }

  @override
  Widget build(BuildContext context) {
    final cores = escuro ? CoresBlocos.escuroPadrao : CoresBlocos.claro;
    return MaterialApp(
      title: 'Moore · blocos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: escuro ? Brightness.dark : Brightness.light,
        colorSchemeSeed: cores.roxo,
        scaffoldBackgroundColor: cores.fundo,
        fontFamily: 'Josefin Sans',
        package: pacoteBlocos,
      ),
      home: AmbienteDaLicao(
        registro: registro,
        motores: motores,
        sons: sons,
        estado: estado,
        construtorDeWeb: construirWeb,
        termos: const {
          'hipotenusa': TermoWiki(id: 'hipotenusa', titulo: 'Hipotenusa', texto: 'O lado maior do triângulo retângulo, de frente para o ângulo reto.'),
          'inercia': TermoWiki(id: 'inercia', titulo: 'Inércia', texto: 'A teimosia das coisas: parado quer ficar parado, andando quer continuar andando.'),
          'raio': TermoWiki(id: 'raio', titulo: 'Raio', texto: 'Do centro até a borda. Metade do diâmetro.'),
        },
        child: TemaBlocos.padrao(
          escuro: escuro,
          rascunho: rascunho,
          child: Builder(builder: (context) => _pagina(context, cores)),
        ),
      ),
    );
  }

  Widget _pagina(BuildContext context, CoresBlocos cores) {
    final carregado = catalogo != null && pizza != null;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: cores.fundo,
        title: Text('Blocos do Moore', style: FonteBloco.titulo.estilo(tamanho: 22, cor: cores.tinta, peso: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: rascunho ? 'Traço limpo' : 'Traço de mão (rascunho)',
            icon: Icon(rascunho ? Icons.gesture_rounded : Icons.crop_square_rounded),
            onPressed: () => setState(() => rascunho = !rascunho),
          ),
          IconButton(
            tooltip: sons.ligado ? 'Desligar som' : 'Ligar som',
            icon: Icon(sons.ligado ? Icons.volume_up_rounded : Icons.volume_off_rounded),
            onPressed: () => setState(() => sons.ligado = !sons.ligado),
          ),
          IconButton(
            tooltip: escuro ? 'Modo claro' : 'Modo escuro',
            icon: Icon(escuro ? Icons.light_mode_rounded : Icons.dark_mode_rounded),
            onPressed: () => setState(() => escuro = !escuro),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: aba,
        onDestinationSelected: (i) => setState(() => aba = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.widgets_outlined), label: 'Blocos'),
          NavigationDestination(icon: Icon(Icons.menu_book_rounded), label: 'Lição'),
          NavigationDestination(icon: Icon(Icons.smartphone_rounded), label: 'Páginas'),
        ],
      ),
      body: !carregado
          ? const Center(child: CircularProgressIndicator())
          : switch (aba) {
              1 => PaginaLicao(licao: pizza!, registro: registro),
              2 => PaginaDePaginas(registro: registro, catalogo: catalogo!),
              _ => PaginaBlocos(registro: registro, catalogo: catalogo!),
            },
    );
  }
}
