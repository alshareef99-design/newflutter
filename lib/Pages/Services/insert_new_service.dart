import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Models/service_category.dart';
import 'package:lsc/Models/service_category_files.dart';
import 'package:lsc/Pages/Services/category_item.dart';
import 'package:lsc/Pages/Services/service_form.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/noti_provider.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';
import '../../Widgets/custom_alert_dialog.dart';

class InsertNewService extends StatefulWidget {
  const InsertNewService({super.key});

  @override
  State<InsertNewService> createState() => _InsertNewServiceState();
}

class _InsertNewServiceState extends State<InsertNewService> {
  TextEditingController requestNameTextController = TextEditingController();
  TextEditingController requestDetailsController = TextEditingController();

  TextEditingController consultingTypeController = TextEditingController();
  TextEditingController consultingDateController = TextEditingController();
  TextEditingController consultingTimeController = TextEditingController();
  List<ServiceCategoryFiles> files = [];

  List<ServiceCategory> category = [];
  bool isLoading = false;
  bool isSubmitting = false;
  bool isForm = false;
  ServiceCategory? targetForm;

  getCats() async {
    setState(() {
      isLoading = true;
      selectedIndex = -1;
    });
    try {
      if (previousCategory.isEmpty) {
        List<ServiceCategory> _category = await ServicesApis.getCategories();
        setState(() {
          category = _category;
        });
      } else {
        List<ServiceCategory> _category = await ServicesApis.getCategories(
            parent: previousCategory.last.name);
        setState(() {
          category = _category;
        });
      }
    } catch (ex) {
      throw ex;
    }
    setState(() {
      isLoading = false;
    });
  }

  @override
  void initState() {
    super.initState();
    getCats();
  }

  int selectedIndex = -1;

  List<ServiceCategory> previousCategory = [];

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
        Provider.of<NotificationProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    bool areAllRequiredFilesPresent(List<ServiceCategoryFiles> allFiles,
        List<ServiceCategoryFiles> insertedFiles) {
      final requiredFileNames = allFiles
          .where((file) => file.isRequired)
          .map((file) => file.fileName)
          .toSet();

      final insertedFileNames =
          insertedFiles.map((file) => file.fileName).toSet();

      return insertedFileNames.containsAll(requiredFileNames);
    }

    bool isAllValid() {
      if (previousCategory.first.name == "الاستشارات") {
        List<ServiceCategoryFiles> requiredFiles = targetForm!.fileNames
            .where((file) => file.isRequired == true)
            .toList();
        return requestNameTextController.text.isNotEmpty &&
            requestDetailsController.text.isNotEmpty &&
            consultingDateController.text.isNotEmpty &&
            consultingTimeController.text.isNotEmpty &&
            consultingTypeController.text.isNotEmpty &&
            areAllRequiredFilesPresent(requiredFiles, files);
      } else {
        List<ServiceCategoryFiles> requiredFiles = targetForm!.fileNames
            .where((file) => file.isRequired == true)
            .toList();
        return requestNameTextController.text.isNotEmpty &&
            requestDetailsController.text.isNotEmpty &&
            areAllRequiredFilesPresent(requiredFiles, files);
      }
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: Directionality(
            textDirection:
                uiProvider.isAr ? TextDirection.rtl : TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localizations.translate("newServiceBtn"),
                  style: TextStyle(
                    color: customColors.primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Icon(
                      PhosphorIcons.x_bold,
                      color: customColors.primaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(
          height: 5,
        ),
        Text(
          localizations.translate("newServService"),
          style: TextStyle(
            color: customColors.primaryText,
            fontFamily: uiProvider.fontFamily,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(
          height: 5,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: GestureDetector(
                onTap: () async {
                  setState(() {
                    isForm = false;
                    isLoading = true;
                    previousCategory.clear();
                  });
                  await getCats();
                },
                child: Icon(
                  PhosphorIcons.house_fill,
                  color: customColors.primaryText,
                ),
              ),
            ),
            const SizedBox(
              width: 12,
            ),
            Expanded(
              child: SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: previousCategory.length,
                  cacheExtent: 9999,
                  padding: const EdgeInsets.all(0),
                  itemBuilder: (BuildContext context, int index) {
                    return Center(
                      child: GestureDetector(
                        onTap: () async {
                          while (previousCategory.isNotEmpty &&
                              previousCategory.last.name !=
                                  previousCategory[index].name) {
                            previousCategory.removeLast();
                          }
                          setState(() {
                            isForm = false;
                            isLoading = true;
                          });
                          await getCats();
                        },
                        child: Text(
                          "${previousCategory[index].name} / ",
                          style: TextStyle(
                            color: customColors.primaryText,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(
          height: 5,
        ),
        isForm
            ? Expanded(
                child: SingleChildScrollView(
                  child: targetForm != null
                      ? ServiceForm(
                          item: targetForm!,
                          requestName: requestNameTextController,
                          requestDetails: requestDetailsController,
                          consultingType: consultingTypeController,
                          consultingDate: consultingDateController,
                          consultingTime: consultingTimeController,
                          files: files,
                          isConsulting:
                              previousCategory.first.name == "الاستشارات",
                          reCheck: () {
                            setState(() {});
                          })
                      : const SizedBox(),
                ),
              )
            : Expanded(
                child: isLoading
                    ? Center(
                        child: CircularProgressIndicator(
                          color: customColors.primaryText,
                        ),
                      )
                    : ListView.builder(
                        scrollDirection: Axis.vertical,
                        itemCount: category.length,
                        cacheExtent: 9999,
                        padding: const EdgeInsets.all(0),
                        itemBuilder: (BuildContext context, int index) {
                          return GestureDetector(
                            onTap: () async {
                              setState(() {
                                selectedIndex = index;
                              });
                            },
                            child: Container(
                              margin: const EdgeInsets.all(5),
                              decoration: ShapeDecoration(
                                shape: RoundedRectangleBorder(
                                  side: BorderSide(
                                      width: 0.50,
                                      color: !uiProvider.isDarkMode
                                          ? customColors.secondary
                                          : customColors.primaryText),
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(15)),
                                ),
                              ),
                              child: CategoryItem(
                                isSelected: selectedIndex == index,
                                item: category[index],
                              ),
                            ),
                          );
                        },
                      ),
              ),
        selectedIndex == -1
            ? const SizedBox()
            : isForm
                ? isAllValid()
                    ? isSubmitting?CircularProgressIndicator(color: customColors.secondary,): DefaultButton(
                        text: localizations.translate("addRequest"),
                        btnColor: customColors.secondary,
                        btnSHColor: customColors.secondarySh,
                        onTap: () async {
                          setState(() {
                            isSubmitting=true;
                          });
                          if (previousCategory.first.name == "الاستشارات") {
                            List<ServiceCategory> toSubmit = previousCategory;
                            toSubmit.add(targetForm!);
                            var a = {
                              "title": requestNameTextController.text,
                              "description": requestDetailsController.text,
                              "date": consultingDateController.text,
                              "consultation_type":
                                  consultingTypeController.text,
                              "start_time": consultingTimeController.text,
                              "main_category_id": "الاستشارات",
                              "category_id": targetForm!.name.toString(),
                              "breadcrumb":
                                  toSubmit.map((e) => e.name).join("/"),
                            };

                            try {
                              var res = await ServicesApis.createTransaction(
                                  a, files);

                              setState(() {
                                isSubmitting=false;
                              });
                              Navigator.of(context).pop(true);
                            } catch (ex) {

                              setState(() {
                                isSubmitting=false;
                              });
                              Navigator.of(context).pop(ex.toString());
                            }
                          } else {
                            List<ServiceCategory> toSubmit = previousCategory;
                            toSubmit.add(targetForm!);
                            var a = {
                              "title": requestNameTextController.text,
                              "description": requestDetailsController.text,
                              "main_category_id": "التقاضي",
                              "category_id": targetForm!.name.toString(),
                              "breadcrumb":
                                  toSubmit.map((e) => e.name).join("/"),
                            };
                            try {
                              var res = await ServicesApis.createTransaction(
                                  a, files);
                              Navigator.of(context).pop(true);
                            } catch (ex) {
                              Navigator.of(context).pop(ex);
                            }
                          }
                        },
                      )
                    : const SizedBox()
                : DefaultButton(
                    text: localizations.translate("next"),
                    btnColor: customColors.secondary,
                    btnSHColor: customColors.secondaryH,
                    onTap: () async {
                      if (selectedIndex != -1) {
                        if (category[selectedIndex].fileNames.isNotEmpty) {
                          setState(() {
                            isForm = true;
                            targetForm = category[selectedIndex];
                            requestNameTextController = TextEditingController();
                            requestDetailsController = TextEditingController();
                            files = [];
                          });
                        } else {
                          if (!previousCategory
                              .contains(category[selectedIndex])) {
                            previousCategory.add(category[selectedIndex]);
                          }
                          try {
                            await getCats();
                          } catch (ex) {
                            setState(() {
                              isForm = false;
                              isLoading = false;
                            });
                            showDialog(
                              barrierColor: Colors.black26,
                              context: context,
                              builder: (cont) {
                                return CustomAlertDialog(
                                  title: localizations.translate("globalError"),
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
                        }
                      }
                    },
                  ),
        DefaultButton(
          text: localizations.translate("cancel"),
          onTap: () {
            Navigator.of(context).pop(false);
          },
          btnColor: customColors.primary,
          btnSHColor: customColors.primarySh,
        )
      ],
    );
  }
}
