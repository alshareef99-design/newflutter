import 'package:flutter/material.dart';
import 'package:lsc/Helper/utilities.dart';

class IconView extends StatelessWidget {
  final IconData icon ;
  final Color? color ;
  const IconView({super.key, required this.icon, this.color});

  @override
  Widget build(BuildContext context) {
    return  Container(
      decoration: BoxDecoration(color:color?.withOpacity(0.15)?? customColors.primaryBG, borderRadius: BorderRadius.circular(10)),
      padding: EdgeInsets.all(5),
      child: Icon(
        icon,
        color: color??customColors.secondary,
        size: 20,
      ),
    );
  }
}
