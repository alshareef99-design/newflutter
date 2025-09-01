import 'package:flutter/material.dart';



class MyContainer extends StatelessWidget {
  final alignment;
  final padding;
  final color;
  final decoration;
  final foregroundDecoration;
  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final Clip clipBehavior;
  final margin;
  final transform;
  final transformAlignment;
  final Widget? child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool isAnimation;

  const MyContainer(
      {Key? key,
      this.alignment,
      this.padding,
      this.color,
      this.decoration,
      this.foregroundDecoration,
      this.margin,
      this.transform,
      this.transformAlignment,
      this.child,
      this.width,
      this.height,
      this.constraints,
      this.onTap, this.isAnimation=false, this.clipBehavior=Clip.none, this.onLongPress})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Duration(milliseconds:isAnimation?5000:0 ),
      margin: margin,
      color: color,
      clipBehavior:decoration!=null?Clip.hardEdge : clipBehavior,
      alignment: alignment,
      decoration: decoration,
      width: width,
      height: height,curve: Curves.easeOutExpo,
      child: Material(
        color: Colors.transparent,
        child: Ink(
          child: InkWell(
            onTap: onTap,
            onLongPress: onLongPress,
            child: Padding(
              padding: padding ?? EdgeInsets.zero,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

