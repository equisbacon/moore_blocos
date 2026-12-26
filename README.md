# moore_blocos

Pacote Flutter com os blocos, páginas e perguntas das lições do Moore. Cada bloco lê o JSON do catálogo (formato editor.js) e aceita os parâmetros e tunes definidos nele. O bloco `interativo` usa os motores do [moore-engine](https://github.com/equisbacon/moore-engine).

## Uso

```dart
final licao = Licao.deJson(jsonDecode(texto));
AmbienteDaLicao(
  registro: registroDeBlocosPadrao(),
  motores: registroPadrao(),
  estado: EstadoDaLicao(),
  child: TemaBlocos(
    cores: CoresBlocos.claro,
    child: PaginaDeConteudo(pagina: licao.paginas.first),
  ),
);
```

Um bloco solto: `BlocoView(bloco: Bloco.deJson({...}))`. Tipos que ainda não existem viram um aviso discreto, sem quebrar a página.

## Desenvolvimento

- Flutter 3.50.3. Sem `material.dart` no pacote (só widgets); a vitrine usa `material_ui`.
- `moore_motor` vem por git (repositório privado). Para usar a cópia local, crie `pubspec_overrides.yaml` (fica fora do git):

  ```yaml
  dependency_overrides:
    moore_motor:
      path: ../moore-engine
  ```

  Em `example/` o caminho é `../../moore-engine`.
- `flutter analyze` e `flutter test`. Os testes desenham todos os exemplos do catálogo (claro, escuro, rascunho e limpo) e as páginas da lição da pizza.
- Catálogo: `ferramentas/exportar_catalogo.js` gera `test/fixtures/catalogo.json` a partir de `catalogo/codigo/` (data.js, data2.js, pagesdata.js, pages3.js).

## Vitrine

```
cd example
flutter build web --release --no-web-resources-cdn --base-href /blocos/
```

Publicada em https://testes.moore.app.br/blocos/ . Parâmetros: `?bloco=anotacao`, `?aba=licao`, `?tema=escuro`, `?rascunho=0`.

## Roteiro

0.1 fundação e 12 blocos básicos · 0.2 alternante, interação simples e biografia (feito) · 0.3 perguntas (19 de 19 modos, feito) · 0.4 quadrinhos (feito) · 0.5 dados (feito) · 0.6 mídia e fórmulas (feito) · 0.7 gêneros falsos (Y, Insta, chat, notificação, manchete; feito) · 0.8 atividades e código (resolvido, dicas, html, incorporar, codigo; feito, 42 de 42 blocos) · 0.9 páginas especiais, parte 1 (cartas, livro, jornal, carta, caderno, podcast, chat, blog, vídeo, feed, curtos, stories; feito) · 0.10 páginas especiais, parte 2 (manual, receita, mapa, dossiê, verbete, e-mail, terminal, prova, bula, cardápio, busca, diário; feito, 24 de 24 tipos) · 1.0 lição da pizza inteira.
