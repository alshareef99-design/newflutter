import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/drop_down_item.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:provider/provider.dart';

class DropDownItems extends StatefulWidget {
  final Function onChange;
  final Function onSave;
  final String initialValue;
  final String title;
  final List<DropDownItem> items;

  const DropDownItems(
      {super.key,
      required this.onChange,
      required this.onSave,
      required this.title,
      required this.items,
      required this.initialValue});

  @override
  State<DropDownItems> createState() => _DropDownItemsState();
}

class _DropDownItemsState extends State<DropDownItems> {
  @override
  Widget build(BuildContext context) {
    return DropDown(
        onChange: widget.onChange,
        onSave: widget.onSave,
        title: widget.title,
        items: widget.items,
        initialValue: widget.initialValue);
  }
}

class DropDown extends StatefulWidget {
  final Function onChange;
  final Function onSave;
  final String initialValue;
  final String title;
  final List<DropDownItem> items;

  const DropDown(
      {super.key,
      required this.onChange,
      required this.onSave,
      required this.title,
      required this.items,
      required this.initialValue});

  @override
  State<DropDown> createState() => _DropDownState();
}

class _DropDownState extends State<DropDown> {
  late List<DropDownItem> _futureItems;

  String? selectedValue;
  final TextEditingController textEditingController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _futureItems = widget.items;
    setState(() {
      if (widget.initialValue != "") selectedValue = widget.initialValue;
    });
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    return SizedBox(
      child: DropdownButtonFormField2<String>(
        isExpanded: true,
        isDense: true,
        buttonStyleData: ButtonStyleData(
          height: 52,
          width: 160,
          padding: const EdgeInsets.only(left: 14, right: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: customColors.hintPrimary,
              width: 1.0,
            ),
            color: customColors.backgroundF,
          ),
        ),
        decoration: InputDecoration(
          contentPadding: EdgeInsets.zero,
          enabledBorder: const OutlineInputBorder(
            borderSide: BorderSide(
              color: Colors.transparent,
            ),
          ),
          focusColor: Colors.transparent,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(
              color: customColors.primaryText,
            ),
          ),
          border: OutlineInputBorder(
            borderSide: BorderSide(
              color: customColors.primaryText,
            ),
          ),
        ),
        hint: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            widget.title,
            style: TextStyle(
              color: customColors.primaryText,
              fontSize: 14,
              fontFamily: uiProvider.fontFamily,

              letterSpacing: 0.50,
            ),
          ),
        ),
        items: _futureItems.map((item) {
          return DropdownMenuItem(
            value: item.id.toString(),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                item.name,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: customColors.primaryText,
                  fontFamily: uiProvider.fontFamily,
                ),
              ),
            ),
          );
        }).toList(),
        onChanged: (newVal) {
          setState(() {
            selectedValue = newVal.toString();
          });
          widget.onChange(newVal);
        },
        value: selectedValue,
        validator: (value) {
          if (value == null) {
            return 'اختر';
          }
          return null;
        },
        iconStyleData: IconStyleData(
          icon: Icon(
            PhosphorIcons.caret_down,
            color: customColors.primaryText,
          ),
          iconSize: 18,
        ),
        dropdownStyleData: DropdownStyleData(
          decoration: BoxDecoration(
            color: customColors.backgroundF,
            borderRadius: BorderRadius.circular(15),
          ),
        ),
      ),
    );
  }
}
