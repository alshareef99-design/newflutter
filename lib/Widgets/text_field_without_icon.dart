import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:provider/provider.dart';

import '../Models/app_colors.dart';
import '../Providers/ui_provider.dart';

class TextFieldWithoutIcon extends StatefulWidget {
  final String? text;
  final String? hint;
  final TextEditingController controller;
  final Function onTextChange;
  final String prefixText;
  final double height;
  final bool numbersOnly;
  final int? minLines;

  final bool isEnabled;
  final bool isMobile;

  final TextInputType defaultKey;

  const TextFieldWithoutIcon({
    super.key,
     this.text,
     this.hint,
    required this.controller,
    required this.onTextChange,
    this.prefixText = "",
    this.height = 52,
    this.numbersOnly = false,
    this.isEnabled = true,
    this.defaultKey = TextInputType.text,  this.minLines,  this.isMobile=false,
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
      textDirection: isAR&& !widget.isMobile ? TextDirection.rtl : TextDirection.ltr,
      child: TextFormField(
        controller: widget.controller,
        keyboardType: widget.defaultKey,
        enabled: widget.isEnabled,
        style: TextStyle(color: customColors.primaryText),
        cursorColor: customColors.primaryText,
        minLines: widget.minLines,
        maxLines: widget.minLines==null? 1:null,
        inputFormatters: widget.numbersOnly
            ? [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
              ]
            : [],
        onChanged: (value) => widget.onTextChange(value),
        decoration: InputDecoration(
          labelText: widget.text,
          hintText: widget.hint,
          prefix: Text(
            "${widget.prefixText} ",
            style: TextStyle(
              fontFamily: uiProvider.fontFamily,
              color: customColors.primaryText,
            ),
          ),
          labelStyle: TextStyle(
            fontFamily: uiProvider.fontFamily,
            color: customColors.primaryText,fontSize: 14
          ),
          floatingLabelStyle: TextStyle(
            color: customColors.primaryText,
            fontFamily: uiProvider.fontFamily,fontSize: 14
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
