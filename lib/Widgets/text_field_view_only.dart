import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:provider/provider.dart';

import '../Models/app_colors.dart';
import '../Providers/ui_provider.dart';

class TextFieldViewOnly extends StatefulWidget {
  final String? text;
  final String value;
  final double height;

  const TextFieldViewOnly({
    super.key,
     this.text,
    required this.value,
    this.height = 48,
  });

  @override
  State<TextFieldViewOnly> createState() => _TextFieldViewOnlyState();
}

class _TextFieldViewOnlyState extends State<TextFieldViewOnly> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    bool isAR = uiProvider.isAr;
    return Directionality(
      textDirection: isAR ? TextDirection.rtl : TextDirection.ltr,
      child: TextFormField(
        controller: TextEditingController(text: widget.value),
        keyboardType: TextInputType.text,
        enabled: false,
        style: TextStyle(color: customColors.primaryText),
        cursorColor: customColors.primaryText,
        onChanged: (value) => {},
        decoration: InputDecoration(
          labelText: widget.text,
          labelStyle: TextStyle(
            fontFamily: uiProvider.fontFamily,
            color: customColors.primaryText,
          ),
          floatingLabelStyle: TextStyle(
            color: customColors.primaryText,
            fontFamily: uiProvider.fontFamily,
          ),
          filled: true,
          fillColor: customColors.backgroundF,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.0),
            borderSide: BorderSide(
              color: customColors.hintPrimary,
              width: 1.0,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.0),
            borderSide: BorderSide(
              color: customColors.hintPrimary,
              width: 1.0,
            ),
          ),
          disabledBorder:OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.0),
            borderSide: BorderSide(
              color: customColors.hintPrimary,
              width: 1.0,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.0),
            borderSide: BorderSide(
              color: customColors.hintPrimary,
              width: 1.0,
            ),
          ),
        ),
      ),
    );
  }
}
