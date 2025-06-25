import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:provider/provider.dart';

import '../Models/app_colors.dart';
import '../Providers/ui_provider.dart';

class TextFieldWithoutIcon extends StatefulWidget {
  final String text;
  final TextEditingController controller;
  final Function onTextChange;
  final String prefixText;
  final double height;
  final bool numbersOnly;

  final bool isEnabled;

  final TextInputType defaultKey;

  const TextFieldWithoutIcon({
    super.key,
    required this.text,
    required this.controller,
    required this.onTextChange,
    this.prefixText = "",
    this.height = 48,
    this.numbersOnly = false,
    this.isEnabled = true,
    this.defaultKey = TextInputType.text,
  });

  @override
  State<TextFieldWithoutIcon> createState() => _TextFieldWithoutIconState();
}

class _TextFieldWithoutIconState extends State<TextFieldWithoutIcon> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    bool isAR = uiProvider.isAr;
    return Directionality(
      textDirection: isAR ? TextDirection.rtl : TextDirection.ltr,
      child: TextFormField(
        controller: widget.controller,
        keyboardType: widget.defaultKey,
        enabled: widget.isEnabled,
        style: TextStyle(color: customColors.primaryText),
        cursorColor: customColors.primaryText,
        inputFormatters: widget.numbersOnly
            ? [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ]
            : [],
        onChanged: (value) => widget.onTextChange(value),
        decoration: InputDecoration(
          labelText: widget.text,
          prefix: Text(
            "${widget.prefixText} ",
            style: TextStyle(
              fontFamily: uiProvider.fontFamily,
              color: customColors.primaryText,
            ),
          ),
          labelStyle: TextStyle(
            fontFamily: uiProvider.fontFamily,
            color: customColors.primaryText,
          ),
          floatingLabelStyle: TextStyle(
            color: customColors.primaryText,
            fontFamily: uiProvider.fontFamily,
          ),
          filled: true,
          fillColor: customColors.tertiaryBG,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.0),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.0),
            borderSide: BorderSide(
              color: customColors.tertiaryText,
              width: 1.0,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.0),
            borderSide: BorderSide(
              color: customColors.tertiaryText,
              width: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}
