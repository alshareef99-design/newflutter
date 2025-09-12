import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class SvgView extends StatelessWidget {
  final String icon;
  final double? size;
  final Color? color;
  const SvgView(this.icon, {super.key, this.size, this.color});

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/Images/$icon.svg',
      width: size,
      height: size,
      color: color,
    );
  }
}
