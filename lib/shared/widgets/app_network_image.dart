import 'package:adithya_security_services/shared/widgets/app_network_image_stub.dart'
    if (dart.library.html) 'package:adithya_security_services/shared/widgets/app_network_image_web.dart'
    as impl;
import 'package:flutter/material.dart';

/// Network image that works on mobile and Flutter Web.
///
/// On web, Flutter's default [Image.network] loads via XHR/canvas and fails
/// when the storage host does not send CORS headers (status can still be 200).
/// This widget uses an HTML `<img>` on web so images display cross-origin.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    required this.url,
    super.key,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.alignment = Alignment.center,
    this.errorBuilder,
    this.loadingBuilder,
  });

  final String url;
  final BoxFit fit;
  final double? width;
  final double? height;
  final AlignmentGeometry alignment;
  final ImageErrorWidgetBuilder? errorBuilder;
  final ImageLoadingBuilder? loadingBuilder;

  @override
  Widget build(BuildContext context) {
    return impl.buildAppNetworkImage(
      context: context,
      url: url,
      fit: fit,
      width: width,
      height: height,
      alignment: alignment,
      errorBuilder: errorBuilder,
      loadingBuilder: loadingBuilder,
    );
  }
}
