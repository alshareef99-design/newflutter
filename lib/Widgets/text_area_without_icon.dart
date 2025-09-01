import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:provider/provider.dart';

import '../Models/app_colors.dart';
import '../Providers/ui_provider.dart';

class TextAreaWithoutIcon extends StatefulWidget {
  final String? text;
  final String? hint;
  final TextEditingController controller;
  final Function onTextChange;

  final bool isEnabled;

  const TextAreaWithoutIcon({
    super.key,
     this.text,
    required this.controller,
    required this.onTextChange,
    this.isEnabled = true,  this.hint,
  });

  @override
  State<TextAreaWithoutIcon> createState() => _TextAreaWithoutIconState();
}

class _TextAreaWithoutIconState extends State<TextAreaWithoutIcon> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    bool isAR = uiProvider.isAr;
    return Directionality(
      textDirection: isAR ? TextDirection.rtl : TextDirection.ltr,
      child: TextFormField(
        controller: widget.controller,
        keyboardType: TextInputType.multiline,
        enabled: widget.isEnabled,
        style: TextStyle(color: customColors.primaryText),
        cursorColor: customColors.primaryText,
        maxLines: 4,
        onChanged: (value) => widget.onTextChange(value),
        decoration: InputDecoration(
          labelText: widget.text,
          hintText: widget.hint,
          labelStyle: TextStyle(
            fontFamily: uiProvider.fontFamily,
            color: customColors.primaryText,
          ),alignLabelWithHint: true,
          floatingLabelStyle: TextStyle(
            color: customColors.primaryText,
            fontFamily: uiProvider.fontFamily,
          ),
          filled: true,
          fillColor: customColors.backgroundF,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14.0),
          ),
          enabledBorder: OutlineInputBorder(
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
