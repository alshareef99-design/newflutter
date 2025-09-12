import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:intl/intl.dart' as formatter;
import 'package:lsc/Models/drop_down_item.dart';
import 'package:lsc/Models/service_category.dart';
import 'package:lsc/Models/service_category_files.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'package:lsc/Helper/api_helper.dart';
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
  bool _isLoadingSlots = false;
  String _slotsError = "";

  @override
  void initState() {
    super.initState();
    // Add a listener to the date controller to auto-fetch slots
    widget.consultingDate.addListener(_onDateChanged);
  }

  @override
  void dispose() {
    // Clean up the listener when the widget is disposed
    widget.consultingDate.removeListener(_onDateChanged);
    super.dispose();
  }

  void _onDateChanged() {
    // Clear previous results and trigger the check
    if (widget.consultingDate.text.isNotEmpty) {
      setState(() {
        availableSlots.clear();
        selectedSlot = null;
        widget.consultingTime.text = "";
      });

      _checkAvailableTimes();
    }
  }

  Future<void> _checkAvailableTimes() async {
    if (widget.consultingDate.text.isEmpty) return;

    setState(() {
      _isLoadingSlots = true;
      _slotsError = "";
    });

    try {
      // Map to backend item string (only remote supported for now)
      const backendItem = 'Remote consultation';
      final slots = await ServicesApis.getAvailableDates(
          widget.consultingDate.text, backendItem);
      setState(() {
        availableSlots = slots;
        if (slots.isEmpty) {
          _slotsError = AppLocalizations.of(context)!.translate("noSlotsAvail");
        }
      });
    } catch (e) {
      String errMsg =
          AppLocalizations.of(context)!.translate("error_fetching_slots");
      if (e is ApiException) {
        if (e.toString().contains("417")) {
          errMsg = AppLocalizations.of(context)!.translate("noSlotsAvail");
        } else {
          errMsg = e.message;
        }
      } else {
        if (e.toString().contains("417")) {
          errMsg = AppLocalizations.of(context)!.translate("noSlotsAvail");
        } else {
          errMsg = e.toString();
        }
      }
      setState(() {
        _slotsError = errMsg;
      });
    } finally {
      setState(() {
        _isLoadingSlots = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    // Whether appointment (date & time) fields should be displayed
    final bool showAppointmentFields = widget.consultingType.text != 'wrritten';

    return Container(
      color: Colors.transparent,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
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
            Text(
              localizations.translate("requestName"),
              style: TextStyle(
                color: customColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(
              height: 5,
            ),
            TextFieldWithoutIcon(
              hint: localizations.translate("requestName"),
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
            Text(
              localizations.translate("requestDetails"),
              style: TextStyle(
                color: customColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(
              height: 5,
            ),
            TextAreaWithoutIcon(
              hint: localizations.translate("requestDetails"),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.translate("consultationType"),
                        style: TextStyle(
                          color: customColors.primaryText,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      DropDownItems(
                          onChange: (value) {
                            widget.consultingType.text = value;
                            // If switching to written consultation, clear any selected appointment data
                            if (value == 'wrritten') {
                              widget.consultingDate.clear();
                              widget.consultingTime.clear();
                              setState(() {
                                availableSlots.clear();
                                selectedSlot = null;
                              });
                            }
                            setState(() {
                              widget.reCheck();
                            });
                          },
                          onSave: () {},
                          title: localizations.translate("consultationType"),
                          items: [
                            DropDownItem(
                                id: "wrritten",
                                name: localizations
                                    .translate("emailConsultation")),
               /*             DropDownItem(
                                id: "person",
                                name: localizations
                                    .translate("inPersonConsultation")),*/
                            DropDownItem(
                                id: "remote",
                                name: localizations
                                    .translate("remoteConsultation"))
                          ],
                          initialValue: ""),
                      if (showAppointmentFields) ...[
                        const SizedBox(
                          height: 10,
                        ),
                        Text(
                          localizations.translate("requestedDateTime"),
                          style: TextStyle(
                            color: customColors.primaryText,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Directionality(
                          textDirection: uiProvider.isAr
                              ? TextDirection.ltr
                              : TextDirection.rtl,
                          child: DatePicker(
                            firstDate: DateTime.now(),
                            lastDate:
                                DateTime.now().add(const Duration(days: 60)),
                            hint: localizations.translate("requestedDateTime"),
                            controller: widget.consultingDate,
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        _buildSlotsFeedback(), // UI for loading/error/results
                        const SizedBox(
                          height: 5,
                        ),

                        Wrap(
                          spacing: 8.0,
                          runSpacing: 8.0,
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
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 8, horizontal: 12),
                                  decoration: BoxDecoration(
                                    color: selectedSlot == e
                                        ? customColors.secondary
                                        : customColors.tertiaryBG,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: selectedSlot == e
                                          ? customColors.secondary
                                          : customColors.primaryText,
                                      width: 0.5,
                                    ),
                                  ),
                                  child: Text(
                                    e.fromTime,
                                    style: TextStyle(
                                      color: selectedSlot == e
                                          ? Colors.white
                                          : customColors.primaryText,
                                    ),
                                  ),
                                ),
                              ),
                            )
                          ],
                        )
                      ]
                    ],
                  )
                : const SizedBox(),
            SizedBox(
              height: 10,
            ),
            Text(
              localizations.translate("attachFiles"),
              style: TextStyle(
                color: customColors.primaryText,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(
              height: 10,
            ),
            GridView.count(
              physics: NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              crossAxisSpacing: 5,
              mainAxisSpacing: 5,
              crossAxisCount: 3,
              childAspectRatio: 0.9,
              children: [
                ...widget.item.fileNames.map(
                  (ele) => FileUpload(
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
                )
              ],
            ),
            const SizedBox(
              height: 390,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSlotsFeedback() {
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    if (_isLoadingSlots) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_slotsError.isNotEmpty) {
      return Center(
        child: Text(
          _slotsError,
          style: TextStyle(color: customColors.danger, fontSize: 14),
          textAlign: TextAlign.center,
        ),
      );
    }
    if (availableSlots.isNotEmpty) {
      return Center(
        child: Text(
          localizations.translate("chooseSlot"),
          style: TextStyle(
            color: customColors.primaryText,
          ),
        ),
      );
    }
    return const SizedBox(); // Return empty space if no state matches
  }
}
