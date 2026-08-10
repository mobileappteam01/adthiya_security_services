import 'package:flutter/material.dart';

/// IO / non-web implementation — standard [Image.network].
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
  return Image.network(
    url,
    fit: fit,
    width: width,
    height: height,
    alignment: alignment,
    errorBuilder: errorBuilder,
    loadingBuilder: loadingBuilder,
    filterQuality: FilterQuality.medium,
  );
}
