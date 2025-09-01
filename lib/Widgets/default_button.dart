import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Models/app_colors.dart';
import '../Providers/ui_provider.dart';

class DefaultButton extends StatefulWidget {
  final String text;
  final Function onTap;
  final Color btnColor;
  final Color btnSHColor;
  final Color? textColor;
  final double paddingBottom;
  final double textSize;
  final double btnHeight;
  final bool isEnabled;
  final bool isExpanded;

  const DefaultButton({
    super.key,
    required this.text,
    required this.onTap,
    required this.btnColor,
    required this.btnSHColor,
    this.isEnabled = true,
    this.isExpanded = true,
    this.textSize = 18,
    this.btnHeight = 50,
    this.paddingBottom = 5,  this.textColor,
  });

  @override
  State<DefaultButton> createState() => _DefaultButtonState();
}

class _DefaultButtonState extends State<DefaultButton> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    return Container(
      width:widget.isExpanded?  MediaQuery.of(context).size.width:null,
      height: widget.btnHeight,
      margin:
          EdgeInsets.fromLTRB(0, widget.paddingBottom, 0, widget.paddingBottom),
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
      child: ElevatedButton(
        onPressed: widget.isEnabled ? () => widget.onTap() : null,
        style: ButtonStyle(
          shape: WidgetStateProperty.all<RoundedRectangleBorder>(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          shadowColor: WidgetStateProperty.all(widget.btnColor.withOpacity(.5)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => widget.isEnabled
                ? widget.btnColor
                : widget.btnColor.withOpacity(.2),
          ),
        ),
        child: Text(
          widget.text,
          style: TextStyle(
            fontFamily: uiProvider.fontFamily,
            color:widget.textColor?? Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: widget.textSize,
          ),
        ),
      ),
    );
  }
}
