import 'package:flutter/material.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/utilities.dart';

class GlobalContainer extends StatelessWidget {
  final Widget child;
  final bool withColor ;
  final bool withInfinity ;
  const GlobalContainer({super.key, required this.child, this.withColor=true, this.withInfinity=true});

  @override
  Widget build(BuildContext context) {
    return Container(
      height:withInfinity? double.infinity:null,
      padding:!withColor?EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 16,vertical: 16).copyWith(bottom: 0),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: !uiProvider.isDarkMode
              ? [
            OldLightMode.newprimaryBG,
            OldLightMode.newprimaryBG,
            customColors.primaryH,
            // customColors.primaryH
          ]
              : [customColors.primaryH, customColors.secondaryBG],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child:!withColor? child: Container(
        clipBehavior: Clip.hardEdge,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16)
        ),
          child: child),
    );
  }
}
