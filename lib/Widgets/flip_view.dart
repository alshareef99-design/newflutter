import 'dart:math';
import 'package:flutter/material.dart';
import 'package:lsc/Helper/utilities.dart';

class FlipView extends StatelessWidget {
  final Widget? child ;
  const FlipView({Key? key, this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {

    return  Transform(alignment: Alignment.center, transform: Matrix4.rotationY(!uiProviderL.isAr ? 0 : pi), child:child);
  }
}
