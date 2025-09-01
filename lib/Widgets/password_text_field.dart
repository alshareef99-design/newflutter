import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:provider/provider.dart';

import '../Models/app_colors.dart';
import '../Providers/ui_provider.dart';

class PasswordTextField extends StatefulWidget {
  final TextEditingController controller;
  final Function onTextChange;
  final String? text;
  final String? hint;

  const PasswordTextField(
      {super.key,
      required this.controller,
      required this.onTextChange,
       this.text, this.hint});

  @override
  State<PasswordTextField> createState() => _PasswordTextFieldState();
}

class _PasswordTextFieldState extends State<PasswordTextField> {
  bool _obscureText = true;

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    bool isAR = uiProvider.isAr;
    return Directionality(
      textDirection: isAR ? TextDirection.rtl : TextDirection.ltr,
      child: TextField(
        controller: widget.controller,
        onChanged: (value) {
          widget.onTextChange(value);
        },
        style: TextStyle(color: customColors.primaryText),
        enableSuggestions: !_obscureText,
        autocorrect: !_obscureText,
        cursorColor: Colors.white,
        textAlign: isAR ? TextAlign.right : TextAlign.left,
        decoration: InputDecoration(
          suffixIcon: IconButton(
            icon: Icon(
              _obscureText ? PhosphorIcons.eye_closed_light : PhosphorIcons.eye,
              color: Colors.grey,
            ),
            onPressed: () {
              setState(() {
                _obscureText = !_obscureText;
              });
            },
          ),
          labelText: widget.text,
          hintText: widget.hint,
          labelStyle: TextStyle(
            color: customColors.primaryText,
            fontWeight: FontWeight.w400,
            fontFamily: uiProvider.fontFamily,
            fontSize: 16,
          ),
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
        keyboardType: TextInputType.visiblePassword,
        obscureText: _obscureText,
      ),
    );
  }
}
