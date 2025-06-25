import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:intl/intl.dart' as formatter;
import 'package:lsc/Models/drop_down_item.dart';
import 'package:lsc/Models/service_category.dart';
import 'package:lsc/Models/service_category_files.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'package:lsc/Widgets/date_picker.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/drop_down_items.dart';
import 'package:lsc/Widgets/file_upload.dart';
import 'package:lsc/Widgets/icon_button.dart';
import 'package:lsc/Widgets/text_area_without_icon.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Models/available_slots.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/ui_provider.dart';
import '../../Widgets/custom_alert_dialog.dart';

class ServiceForm extends StatefulWidget {
  final ServiceCategory item;
  final bool isConsulting;
  final TextEditingController requestName;
  final TextEditingController requestDetails;
  final TextEditingController consultingType;
  final TextEditingController consultingDate;
  final TextEditingController consultingTime;

  final List<ServiceCategoryFiles> files;

  final Function() reCheck;

  const ServiceForm({
    super.key,
    required this.item,
    required this.isConsulting,
    required this.requestName,
    required this.requestDetails,
    required this.consultingType,
    required this.consultingDate,
    required this.consultingTime,
    required this.reCheck,
    required this.files,
  });

  @override
  State<ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<ServiceForm> {
  List<AvailableSlots> availableSlots = [];
  AvailableSlots? selectedSlot;

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    checkAvailableTimes() async {
      if (widget.consultingDate.text != "") {
        try {
          var a = await ServicesApis.getAvailableDates(
              widget.consultingDate.text, widget.consultingType.text);
          setState(() {
            availableSlots = a;
          });
          if (a == []) {
            showDialog(
              barrierColor: Colors.black26,
              context: context,
              builder: (cont) {
                return CustomAlertDialog(
                  title: localizations.translate("noSlotsAvail") +
                      widget.consultingDate.text,
                  description: "",
                  backColor: customColors.secondaryBG,
                  height: 180,
                  confirmText: localizations.translate("itsOk"),
                  submitColor: customColors.primary,
                  textColor: customColors.primaryText,
                  pop: true,
                  onConfirm: () {},
                );
              },
            );
          }
        } catch (ex) {
          showDialog(
            barrierColor: Colors.black26,
            context: context,
            builder: (cont) {
              return CustomAlertDialog(
                title: localizations.translate("noSlotsAvail") +
                    widget.consultingDate.text,
                description: "",
                backColor: customColors.secondaryBG,
                height: 180,
                confirmText: localizations.translate("itsOk"),
                submitColor: customColors.primary,
                textColor: customColors.primaryText,
                pop: true,
                onConfirm: () {},
              );
            },
          );
        }
      } else {}
    }

    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Column(
        children: [
          widget.item.notes != null
              ? DottedBorder(
                  color: customColors.primaryText,
                  padding: const EdgeInsets.all(10),
                  dashPattern: const [10, 5],
                  radius: const Radius.circular(4),
                  strokeWidth: .5,
                  child: Text(
                    widget.item.notes!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: customColors.primaryText,
                      fontFamily: uiProvider.fontFamily,
                      fontSize: 14,
                    ),
                  ),
                )
              : const SizedBox(),
          const SizedBox(
            height: 15,
          ),
          TextFieldWithoutIcon(
            text: localizations.translate("requestName"),
            controller: widget.requestName,
            onTextChange: (aa) {
              setState(() {
                widget.reCheck();
              });
            },
          ),
          const SizedBox(
            height: 10,
          ),
          TextAreaWithoutIcon(
            text: localizations.translate("requestDetails"),
            controller: widget.requestDetails,
            onTextChange: (aa) {
              setState(() {
                widget.reCheck();
              });
            },
          ),
          const SizedBox(
            height: 10,
          ),
          widget.isConsulting
              ? Column(
                  children: [
                    DropDownItems(
                        onChange: (value) {
                          widget.consultingType.text = value;
                          setState(() {
                            widget.reCheck();
                          });
                        },
                        onSave: () {},
                        title: localizations.translate("consultationType"),
                        items: [
                          DropDownItem(
                              id: "wrritten",
                              name: localizations.translate("emailConsultation")),
                          DropDownItem(
                              id: "person",
                              name: localizations
                                  .translate("inPersonConsultation")),
                          DropDownItem(
                              id: "remote",
                              name:
                                  localizations.translate("remoteConsultation"))
                        ],
                        initialValue: ""),
                    const SizedBox(
                      height: 10,
                    ),
                    Directionality(
                      textDirection: uiProvider.isAr
                          ? TextDirection.ltr
                          : TextDirection.rtl,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: 100,
                            child: DefaultButton(
                              text: localizations.translate("checkDate"),
                              onTap: () {
                                FocusManager.instance.primaryFocus?.unfocus();
                                checkAvailableTimes();
                              },
                              btnColor: customColors.secondary,
                              btnSHColor: Colors.transparent,
                            ),
                          ),
                          const SizedBox(
                            width: 5,
                          ),
                          Expanded(
                            child: DatePicker(
                              label:
                                  localizations.translate("requestedDateTime"),
                              controller: widget.consultingDate,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    availableSlots.isNotEmpty
                        ? Text(
                            localizations.translate("chooseSlot"),
                            style: TextStyle(
                              color: customColors.primaryText,
                            ),
                          )
                        : const SizedBox(),
                    const SizedBox(
                      height: 5,
                    ),
                    Wrap(
                      children: [
                        ...availableSlots.map(
                          (e) => GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedSlot = e;
                                widget.consultingTime.text = e.fromTime;
                                widget.reCheck();
                              });
                            },
                            child: Container(
                              width: MediaQuery.of(context).size.width / 3 - 20,
                              padding: const EdgeInsets.all(5),
                              margin: const EdgeInsets.all(5),
                              decoration: ShapeDecoration(
                                color: selectedSlot != null && selectedSlot == e
                                    ? customColors.primaryText
                                    : customColors.tertiaryBG,
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                    width: 0.50,
                                    color: customColors.primaryText,
                                  ),
                                  borderRadius: const BorderRadius.all(
                                    Radius.circular(5),
                                  ),
                                ),
                              ),
                              child: Text(
                                "AT ${formatter.DateFormat("hh:mm a").format(formatter.DateFormat("HH:mm").parse(e.fromTime.toString()))}",
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color:
                                      selectedSlot != null && selectedSlot == e
                                          ? customColors.tertiaryBG
                                          : customColors.primaryText,
                                ),
                              ),
                            ),
                          ),
                        )
                      ],
                    )
                  ],
                )
              : const SizedBox(),
          Wrap(
            spacing: 15,
            children: [
              ...widget.item.fileNames.map(
                (ele) => Padding(
                  padding: const EdgeInsets.only(top: 15),
                  child: FileUpload(
                    text: ele.fileName,
                    isRequired: ele.isRequired,
                    isMultiple: ele.isMultiple,
                    onAdd: (file) {
                      ServiceCategoryFiles newFile = ServiceCategoryFiles(
                          fileName: ele.fileName,
                          isRequired: ele.isRequired,
                          isMultiple: ele.isMultiple,
                          file: file);
                      int existingIndex = widget.files.indexWhere(
                          (file) => file.fileName == newFile.fileName);

                      if (existingIndex != -1) {
                        setState(() {
                          widget.files[existingIndex] = newFile;
                        });
                      } else {
                        setState(() {
                          widget.files.add(newFile);
                        });
                      }
                      setState(() {
                        widget.reCheck();
                      });
                    },
                  ),
                ),
              )
            ],
          )
        ],
      ),
    );
  }
}
