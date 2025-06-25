import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:provider/provider.dart';

import '../Models/app_colors.dart';
import '../Providers/ui_provider.dart';

class DatePicker extends StatefulWidget {
  final TextEditingController controller;
  final String label;

  const DatePicker({Key? key, required this.controller, required this.label})
      : super(key: key);

  @override
  _DatePicker createState() => _DatePicker();
}

class _DatePicker extends State<DatePicker> {
  DateTime selectedDate = DateTime.now();

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2015, 8),
      lastDate: DateTime(2101),
      builder: (context, child) {
        final customColors = Theme.of(context).extension<AppColors>()!;
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: customColors.tertiaryBG,
              onPrimary: Colors.white,
              surface: customColors.primaryText,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor:
                Colors.white,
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
          labelStyle: TextStyle(
              fontFamily: uiProvider.fontFamily,
              color: customColors.primaryText),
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
