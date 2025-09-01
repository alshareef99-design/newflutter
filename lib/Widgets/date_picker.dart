import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:provider/provider.dart';

import '../Models/app_colors.dart';
import '../Providers/ui_provider.dart';

class DatePicker extends StatefulWidget {
  final TextEditingController controller;
  final String? label;
  final String? hint;
  final DateTime? firstDate;
  final DateTime? lastDate;

  const DatePicker(
      {super.key,
      required this.controller,
       this.label,
       this.hint,
      this.firstDate,
      this.lastDate});

  @override
  _DatePicker createState() => _DatePicker();
}

class _DatePicker extends State<DatePicker> {
  DateTime selectedDate = DateTime.now();

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: widget.firstDate ?? DateTime(2015, 8),
      lastDate: widget.lastDate ?? DateTime(2101),
      builder: (context, child) {
        final theme = Theme.of(context);
        final customColors = theme.extension<AppColors>()!;
        return Theme(
          data: theme.copyWith(
            colorScheme: theme.colorScheme.copyWith(
              primary: customColors.secondary,
              onPrimary: Colors.white,
              surface: customColors.tertiaryBG,
              onSurface: customColors.primaryText,
            ),
            dialogTheme:
                DialogThemeData(backgroundColor: customColors.secondaryBG),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != selectedDate) {
      setState(() {
        selectedDate = picked;
        widget.controller.value =
            TextEditingValue(text: picked.toLocal().toString().split(' ')[0]);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: TextFormField(
        controller: widget.controller,
        style: TextStyle(color: customColors.primaryText),
        cursorColor: customColors.primaryText,
        onTap: () {
          _selectDate(context);
        },
        textAlign: TextAlign.right,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
          labelStyle: TextStyle(
              fontFamily: uiProvider.fontFamily,
              color: customColors.primaryText),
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
