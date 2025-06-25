import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Models/app_colors.dart';
import '../Providers/ui_provider.dart';

class DefaultButtonWithIcon extends StatefulWidget {
  final String text;
  final Color textColor;
  final Function onTap;
  final IconData icon;
  final Color iconColor;
  final Color btnColor;
  final Color btnSHColor;
  final double textSize;
  final EdgeInsetsGeometry margin;

  const DefaultButtonWithIcon({
    super.key,
    required this.text,
    required this.textColor,
    required this.onTap,
    required this.btnColor,
    required this.btnSHColor,
    required this.icon,
    this.iconColor = Colors.white,
    this.textSize = 14,
    this.margin = const EdgeInsets.fromLTRB(0, 10, 0, 20),
  });

  @override
  State<DefaultButtonWithIcon> createState() => _DefaultButtonWithIconState();
}

class _DefaultButtonWithIconState extends State<DefaultButtonWithIcon> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    return Directionality(
      textDirection: uiProvider.isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        width: MediaQuery.of(context).size.width,
        height: 50,
        margin: widget.margin,
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: widget.btnSHColor,
              blurRadius: 16,
              offset: const Offset(0, 4),
              spreadRadius: 0,
            )
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: () => widget.onTap(),
          icon: Icon(
            widget.icon,
            color: widget.iconColor,
          ),
          style: ButtonStyle(
            shape: WidgetStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            shadowColor:
                WidgetStateProperty.all(widget.btnSHColor.withOpacity(.5)),
            backgroundColor: WidgetStateProperty.resolveWith((states) =>
                states.contains(WidgetState.pressed)
                    ? widget.btnColor
                    : widget.btnColor),
          ),
          label: Text(
            widget.text,
            style: TextStyle(
              fontFamily: uiProvider.fontFamily,
              color: widget.textColor,
              fontWeight: FontWeight.bold,
              fontSize: widget.textSize,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ),
      ),
    );
  }
}
