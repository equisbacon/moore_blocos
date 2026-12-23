import 'dart:async';
import 'dart:js_interop';
import 'dart:ui_web' as ui_web;

import 'package:flutter/widgets.dart';
import 'package:moore_blocos/moore_blocos.dart';
import 'package:web/web.dart' as web;

/// Liga os blocos `html` e `incorporar` a um iframe da página (a vitrine é web).
/// O bloco `html` roda com sandbox só de script; o conteúdo avisa a lição com
/// `parent.postMessage({moore: 'resultado', correto: true}, '*')`.
Widget construirWeb(BuildContext context, PaginaIncorporada pagina) => _Iframe(pagina: pagina);

int _contador = 0;

class _Iframe extends StatefulWidget {
  const _Iframe({required this.pagina});
  final PaginaIncorporada pagina;

  @override
  State<_Iframe> createState() => _IframeState();
}

class _IframeState extends State<_Iframe> {
  late final String _tipo = 'moore-iframe-${_contador++}';
  StreamSubscription<web.MessageEvent>? _ouve;

  @override
  void initState() {
    super.initState();
    final p = widget.pagina;
    final el = web.HTMLIFrameElement()
      ..title = p.titulo ?? 'conteúdo incorporado'
      ..style.width = '100%'
      ..style.height = '100%'
      ..style.border = '2px solid #cfc6ae'
      ..style.borderRadius = '14px'
      ..style.background = '#fff';
    if (p.html != null) {
      el.setAttribute('sandbox', 'allow-scripts');
      el.srcdoc = '<style>body{font:16px system-ui;margin:12px;color:#222}</style>${p.html}<script>${p.js ?? ''}</script>'.toJS;
    } else if (_ehExemplo(p.url)) {
      // Os exemplos do catálogo apontam para exemplo.org, que não existe.
      el.setAttribute('sandbox', '');
      el.srcdoc = '<style>body{font:16px system-ui;margin:16px;color:#555;text-align:center}b{color:#222}</style><p><b>${p.titulo ?? 'Página externa'}</b></p><p>${p.url}</p><p>Endereço de exemplo. No app, a página real abre aqui dentro.</p>'.toJS;
    } else {
      el.setAttribute('sandbox', 'allow-scripts allow-same-origin allow-popups allow-forms');
      el.src = p.url ?? 'about:blank';
    }
    ui_web.platformViewRegistry.registerViewFactory(_tipo, (int _) => el);
    _ouve = web.window.onMessage.listen((e) {
      if (!(e.source as JSAny?).strictEquals(el.contentWindow as JSAny?).toDart) return;
      final d = e.data.dartify();
      if (d is Map && d['moore'] == 'resultado') widget.pagina.aoResultado?.call(d['correto'] == true);
    });
  }

  static bool _ehExemplo(String? url) {
    final host = Uri.tryParse(url ?? '')?.host ?? '';
    return host.endsWith('exemplo.org') || host.endsWith('example.org');
  }

  @override
  void dispose() {
    _ouve?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HtmlElementView(viewType: _tipo);
}
