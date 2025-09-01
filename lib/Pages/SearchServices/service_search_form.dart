import 'dart:convert';

import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/drop_down_items.dart';
import 'package:lsc/Widgets/svg_view.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Models/drop_down_item.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/ui_provider.dart';

class ServiceSearchForm extends StatefulWidget {
  var formSate;

  ServiceSearchForm({super.key, this.formSate});

  @override
  State<ServiceSearchForm> createState() => _ServiceSearchFormState();
}

var formSate;

class _ServiceSearchFormState extends State<ServiceSearchForm> {
  @override
  void initState() {
    super.initState();
    formSate = {};
    if (widget.formSate != null) {
      formSate.addAll(widget.formSate);
      _reqIDTextController.value =
          TextEditingValue(text: widget.formSate["request_id"] ?? "");
    }
  }

  handleSubmit() async {
    Navigator.pop(context, formSate);
  }

  cancleSearch() async {
    Navigator.pop(context, {});
  }

  final TextEditingController _reqIDTextController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    return Padding(
      padding:
          EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SingleChildScrollView(
        child: Container(
          decoration: ShapeDecoration(
            color: Colors.white,
            shape: RoundedRectangleBorder(
              side: const BorderSide(width: 0.50, color: Color(0x14344054)),
              borderRadius: BorderRadius.circular(21),
            ),
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Center(child: Container(width: 60,height: 5,decoration: BoxDecoration(
                    color: customColors.hintPrimary,
                    borderRadius: BorderRadius.circular(10)
                  ),)),
                  const SizedBox(height: 10,),
                  Directionality(
                    textDirection:
                        uiProvider.isAr ? TextDirection.rtl : TextDirection.ltr,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        SizedBox(width: 40,),
                        Text(
                          localizations.translate("search"),
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            color: customColors.primaryText,
                            fontSize: 22,
                            fontFamily: uiProvider.fontFamily,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.pop(context, widget.formSate);
                          },
                          child: const SvgView('close'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  TextFieldWithoutIcon(
                    text: localizations.translate("servicesRequestId"),
                    controller: _reqIDTextController,
                    onTextChange: (value) {
                      setState(() {
                        formSate['request_id'] = value.toString();
                      });
                    },
                  ),
                  const SizedBox(
                    height: 16,
                  ),
                  DropDownItems(
                      onChange: (value) {
                        setState(() {
                          formSate['types'] = [value.toString()];
                        });
                      },
                      onSave: () {},
                      title: localizations.translate("servicesType"),
                      items: [
                        DropDownItem(
                          id: "Consultation Services",
                          name:
                              localizations.translate("Consultation Services"),
                        ),
                        DropDownItem(
                          id: "Litigation",
                          name: localizations.translate("Litigation"),
                        ),
                        // DropDownItem(
                        //   id: "Administrative services",
                        //   name: localizations
                        //       .translate("Administrative services"),
                        // )
                      ],
                      initialValue: widget.formSate?["types"] != null &&
                              widget.formSate["types"].length > 0
                          ? widget.formSate["types"][0] ?? ""
                          : ""),
                  const SizedBox(
                    height: 16,
                  ),
                  DropDownItems(
                      onChange: (value) {
                        setState(() {
                          formSate['statuses'] = [value.toString()];
                        });
                      },
                      onSave: () {},
                      title: localizations.translate("servicesStatus"),
                      items: [
                        DropDownItem(
                          id: "New",
                          name: localizations.translate("New"),
                        ),
                        DropDownItem(
                          id: "In Progress",
                          name: localizations.translate("In Progress"),
                        ),
                        DropDownItem(
                          id: "On Hold",
                          name: localizations.translate("On Hold"),
                        ),
                        DropDownItem(
                          id: "Done",
                          name: localizations.translate("Done"),
                        ),
                        DropDownItem(
                          id: "Cancelled",
                          name: localizations.translate("Cancelled"),
                        ),
                        DropDownItem(
                          id: "Refund",
                          name: localizations.translate("Refund"),
                        ),
                      ],
                      initialValue: widget.formSate != null &&
                              widget.formSate["statuses"] != null &&
                              widget.formSate["statuses"].length > 0
                          ? widget.formSate["statuses"][0] ?? ""
                          : ""),
                  const SizedBox(
                    height: 16,
                  ),
                ],
              ),
              DefaultButton(
                text: localizations.translate("apply"),
                onTap: handleSubmit,
                btnColor: customColors.secondary,
                btnSHColor: customColors.secondaryH,
              ),
           /*   DefaultButton(
                text: localizations.translate("cancel"),
                onTap: cancleSearch,
                btnColor: customColors.primary,
                btnSHColor: customColors.primarySh,
              ),*/
            ],
          ),
        ),
      ),
    );
  }
}
