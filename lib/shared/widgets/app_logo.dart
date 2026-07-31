import 'package:adithya_security_services/app/assets/app_assets.dart';
import 'package:flutter/widgets.dart';

/// Brand logo rendered without crop, stretch, or recolor.
///
/// Size via [width] / [height]; defaults to intrinsic aspect with
/// [BoxFit.contain].
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.semanticLabel = 'Adithya Security Services logo',
  });

  final double? width;
  final double? height;
  final BoxFit fit;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppAssets.logo,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.high,
      semanticLabel: semanticLabel,
    );
  }
}
