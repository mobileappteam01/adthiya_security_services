import 'dart:html' as html;
import 'dart:ui_web' as ui_web;

import 'package:flutter/material.dart';

final Set<String> _registeredViewTypes = <String>{};

/// Web implementation — HTML `<img>` avoids XHR/CORS canvas decode failures.
Widget buildAppNetworkImage({
  required BuildContext context,
  required String url,
  required BoxFit fit,
  double? width,
  double? height,
  AlignmentGeometry alignment = Alignment.center,
  ImageErrorWidgetBuilder? errorBuilder,
  ImageLoadingBuilder? loadingBuilder,
}) {
  final viewType = 'app-network-image-${Uri.encodeComponent(url)}';

  if (_registeredViewTypes.add(viewType)) {
    ui_web.platformViewRegistry.registerViewFactory(viewType, (int viewId) {
      final img = html.ImageElement()
        ..src = url
        ..draggable = false
        ..style.border = 'none'
        ..style.outline = 'none'
        ..style.width = '100%'
        ..style.height = '100%'
        ..style.objectFit = _cssObjectFit(fit)
        ..style.objectPosition = _cssObjectPosition(alignment);

      img.onError.listen((_) {
        // Keep a blank/broken image; Flutter errorBuilder cannot replace
        // platform views after registration. Parent may still show fallbacks
        // when url is null.
      });

      return img;
    });
  }

  Widget child = HtmlElementView(viewType: viewType);

  if (width != null || height != null) {
    child = SizedBox(width: width, height: height, child: child);
  }

  return child;
}

String _cssObjectFit(BoxFit fit) {
  return switch (fit) {
    BoxFit.contain => 'contain',
    BoxFit.cover => 'cover',
    BoxFit.fill => 'fill',
    BoxFit.fitWidth => 'scale-down',
    BoxFit.fitHeight => 'scale-down',
    BoxFit.none => 'none',
    BoxFit.scaleDown => 'scale-down',
  };
}

String _cssObjectPosition(AlignmentGeometry alignment) {
  if (alignment is! Alignment) {
    return 'center';
  }
  final x = ((alignment.x + 1) / 2) * 100;
  final y = ((alignment.y + 1) / 2) * 100;
  return '${x.toStringAsFixed(1)}% ${y.toStringAsFixed(1)}%';
}
