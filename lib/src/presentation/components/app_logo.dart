import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_svg/svg.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.height, this.width});

  final double? height;
  final double? width;

  static const _assetPath = 'assets/logo/';

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset('${_assetPath}logo.svg', width: width, height: height, fit: BoxFit.contain);
  }

  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties.add(DoubleProperty('height', height));
    properties.add(DoubleProperty('width', width));
  }
}
