{{flutter_js}}
{{flutter_build_config}}

// CanvasKit servido junto com o app (pasta canvaskit/), sem depender do CDN
// do Google. Necessário para o site em PHP funcionar em redes fechadas.
_flutter.loader.load({
  config: { canvasKitBaseUrl: "canvaskit/" },
});
