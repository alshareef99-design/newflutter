import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Fragments/main_fragment.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/service_category.dart';
import 'package:lsc/Models/service_category_files.dart';
import 'package:lsc/Models/subsription.dart';
import 'package:lsc/Pages/Services/category_item.dart';
import 'package:lsc/Pages/Services/service_form.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'package:lsc/Widgets/custom_app_bar.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/noti_provider.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';
import '../../Widgets/custom_alert_dialog.dart';
import '../AvailablePackages/available_packages.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';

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
  bool isLoading = true;
  String _error = "";
  SubscriptionPlan? _subscriptionPlan;

  bool isSubmitting = false;
  bool isForm = false;
  ServiceCategory? targetForm;

  @override
  void initState() {
    super.initState();
    _initializeServiceRequest();
  }

  Future<void> _initializeServiceRequest() async {
    setState(() {
      isLoading = true;
      _error = "";
    });
    try {
      final userProvider =
          Provider.of<PermissionsProvider>(context, listen: false);
      _subscriptionPlan = userProvider.currentUserPlan;
      await _fetchCategories();
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _fetchCategories({String? parent}) async {
    setState(() {
      isLoading = true;
      _error = "";
      if (parent == null) {
        selectedIndex = -1;
      }
    });
    try {
      final newCategories = await ServicesApis.getCategories(parent: parent);
      setState(() {
        category = newCategories;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  bool _hasBalanceForCategory(ServiceCategory cat) {
    if (_subscriptionPlan == null) {
      return false;
    }
    // Check both Arabic and English names for consultation categories
    if (cat.catName.contains("الاستشارات") ||
        cat.catName.contains("Consultations")) {
      return _subscriptionPlan!.remainingConsultationHrs > 0;
    }
    if (cat.catName.contains("التقاضي") || cat.catName.contains("Litigation")) {
      return _subscriptionPlan!.remainingCasesHrs > 0;
    }
    return true;
  }

  void _onCategorySelected(ServiceCategory selectedCat, BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    if (!_hasBalanceForCategory(selectedCat)) {
      showDialog(
        context: context,
        builder: (ctx) => CustomAlertDialog(
          title: localizations.translate("insufficient_balance"),
          description: localizations.translate("insufficient_balance_desc"),
          backColor: customColors.secondaryBG,
          height: 180,
          confirmText: localizations.translate("browse_packages"),
          submitColor: customColors.primary,
          textColor: customColors.primaryText,
          pop: false,
          onConfirm: () {
            // 1. Close the alert dialog
            Navigator.of(ctx, rootNavigator: true).pop();

            // 2. Close the bottom-sheet that hosts InsertNewService
            Navigator.of(ctx, rootNavigator: true).pop();
            Navigator.of(ctx, rootNavigator: true).pop();

            // 3. Navigate to the Available Packages page
            Navigator.of(ctx, rootNavigator: true).push(
              MaterialPageRoute(
                builder: (_) => const MainFragment(
                  indexToStart: 7,
                ),
              ),
            );
          },
        ),
      );
      return;
    }

    setState(() {
      previousCategory.add(selectedCat);
      // If API explicitly flags children OR no files are defined yet, drill down.
      final bool catHasChildren =
          selectedCat.hasChildren > 0 || selectedCat.fileNames.isEmpty;

      if (catHasChildren) {
        // show next level and reset any form state
        isForm = false;
        targetForm = null;
        _fetchCategories(parent: selectedCat.name);
      } else {
        // Leaf node: show the service creation form
        isForm = true;
        targetForm = selectedCat;
      }

      // update visual selection index
      selectedIndex = category.indexOf(selectedCat);
    });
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
      if (previousCategory.first.name == "الاستشارات" ||
          previousCategory.first.name == "Consultations") {
        List<ServiceCategoryFiles> requiredFiles = targetForm!.fileNames
            .where((file) => file.isRequired == true)
            .toList();
        final cType = consultingTypeController.text;
        final bool needsAppointment = cType != 'wrritten';
        return requestNameTextController.text.isNotEmpty &&
            requestDetailsController.text.isNotEmpty &&
            cType.isNotEmpty &&
            (!needsAppointment || (consultingDateController.text.isNotEmpty && consultingTimeController.text.isNotEmpty)) && areAllRequiredFilesPresent(requiredFiles, files);
      } else {
        List<ServiceCategoryFiles> requiredFiles = targetForm!.fileNames
            .where((file) => file.isRequired == true)
            .toList();
        return requestNameTextController.text.isNotEmpty &&
            requestDetailsController.text.isNotEmpty &&
            areAllRequiredFilesPresent(requiredFiles, files);
      }
    }

    return Scaffold(
      appBar: CustomAppBar(title: localizations.translate("newServiceBtn"),),
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Container(
          color: Colors.transparent,
          child: Padding(
            padding: const EdgeInsets.all(16.0)
                .copyWith(bottom: MediaQuery.of(context).padding.bottom),
            child: Column(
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
                        onTap: () {
                          setState(() {
                            isForm = false;
                            previousCategory.clear();
                          });
                          _fetchCategories();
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
                                onTap: () {
                                  final parentToFetch = (index > 0)
                                      ? previousCategory[index - 1].name
                                      : null;
                                  setState(() {
                                    previousCategory.removeRange(
                                        index, previousCategory.length);
                                    isForm = false;
                                  });
                                  _fetchCategories(parent: parentToFetch);
                                },
                                child: Text(
                                  "${translateCategoryName(context, previousCategory[index])} / ",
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
                                  isConsulting: previousCategory.first.name ==
                                          "الاستشارات" ||
                                      previousCategory.first.name ==
                                          "Consultations",
                                  reCheck: () {
                                    setState(() {});
                                  })
                              : const SizedBox(),
                        ),
                      )
                    : Expanded(
                        child: isLoading
                            ? const Center(
                                child: CircularProgressIndicator(),
                              )
                            : GridView.builder(
                                gridDelegate:
                                    const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 1.1,
                                ),
                                padding: const EdgeInsets.only(
                                    left: 15, right: 15, top: 0, bottom: 20),
                                itemCount: category.length,
                                itemBuilder: (BuildContext context, int index) {
                                  final cat = category[index];
                                  final isDisabled = !_hasBalanceForCategory(cat);
                                  return CategoryItem(
                                    title: cat.name,
                                    category: cat, // Pass the category object
                                    isSelected: index == selectedIndex,
                                    // disabled: isDisabled,
                                    onTap: () =>
                                        _onCategorySelected(cat, context),
                                  );
                                },
                              ),
                      ),


                selectedIndex == -1
                    ? const SizedBox()
                    : isForm
                        ? isAllValid()
                            ? isSubmitting
                                ? CircularProgressIndicator(
                                    color: customColors.secondary,
                                  )
                                : DefaultButton(
                                    text: localizations.translate("submit"),
                                    onTap: () async {
                                      if (isAllValid()) {
                                        setState(() => isSubmitting = true);
                                        try {
                                          // 1. Construct the breadcrumb string
                                          final breadcrumb = previousCategory
                                              .map((cat) => cat.catName)
                                              .join('/');

                                          // 2. Assemble the form fields
                                          final fields = {
                                            'main_category_id':
                                                previousCategory.first.catName,
                                            'category_id':
                                                previousCategory.last.catName,
                                            'breadcrumb': breadcrumb,
                                            'title':
                                                requestNameTextController.text,
                                            'description':
                                                requestDetailsController.text,
                                          };

                                          // Add consultation-specific fields if applicable
                                          if (previousCategory.first.name ==
                                                  "الاستشارات" ||
                                              previousCategory.first.name ==
                                                  "Consultations") {
                                            final cType =
                                                consultingTypeController.text;
                                            fields['consultation_type'] = cType;

                                            if (cType != 'wrritten') {
                                              // Only appointment-based types require date & time.
                                              fields['date'] =
                                                  consultingDateController.text;
                                              fields['start_time'] =
                                                  consultingTimeController.text;
                                            }
                                          }

                                          // 3. Call the API
                                          await ServicesApis.createTransaction(
                                              fields, files);

                                          // 4. Handle success
                                          if (!mounted) return;
                                          await showDialog(
                                            context: context,
                                            builder: (ctx) => CustomAlertDialog(
                                              title: localizations
                                                  .translate("success"),
                                              description: localizations.translate(
                                                  "request_submitted_successfully"),
                                              backColor: customColors.secondaryBG,
                                              height: 180,
                                              confirmText: localizations
                                                  .translate("itsOk"),
                                              submitColor: customColors.success,
                                              textColor: customColors.primaryText,
                                              pop: true,
                                              onConfirm: () {},
                                            ),
                                          );
                                          // Close the new service screen and notify caller that a service was added
                                          Navigator.of(context).pop(true);
                                        } catch (e) {
                                          // 5. Handle error
                                          if (!mounted) return;
                                          await showDialog(
                                            context: context,
                                            builder: (ctx) => CustomAlertDialog(
                                              title: localizations
                                                  .translate("globalError"),
                                              description: e.toString(),
                                              backColor: customColors.secondaryBG,
                                              height: 180,
                                              confirmText: localizations
                                                  .translate("itsOk"),
                                              submitColor: customColors.primary,
                                              textColor: customColors.primaryText,
                                              pop: true,
                                              onConfirm: () {},
                                            ),
                                          );
                                        } finally {
                                          setState(() => isSubmitting = false);
                                        }
                                      } else {
                                        // Handle form validation failure
                                        await showDialog(
                                          context: context,
                                          builder: (ctx) => CustomAlertDialog(
                                            title: localizations
                                                .translate("validation_error"),
                                            description: localizations.translate(
                                                "please_fill_all_fields"),
                                            backColor: customColors.secondaryBG,
                                            height: 180,
                                            confirmText:
                                                localizations.translate("itsOk"),
                                            submitColor: customColors.primary,
                                            textColor: customColors.primaryText,
                                            pop: true,
                                            onConfirm: () {},
                                          ),
                                        );
                                      }
                                    },
                                    btnColor: customColors.success,
                                    btnSHColor: customColors.successSh,
                                  )
                            : const SizedBox()
                        : DefaultButton(
                            text: localizations.translate("cancel"),
                            onTap: () {
                              Navigator.of(context).pop(false);
                            },
                            btnColor: customColors.primary,
                            btnSHColor: customColors.primarySh,
                          ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
