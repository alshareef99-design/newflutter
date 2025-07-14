import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Models/requests.dart';
import 'package:lsc/Pages/Dashboard/services_tabs.dart';
import 'package:lsc/Pages/Dashboard/statics_container.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'package:lsc/Widgets/table_view.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/noti_provider.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';

class PowerOfAttorney extends StatefulWidget {
  final AdvancedDrawerController controller;

  const PowerOfAttorney({super.key, required this.controller});

  @override
  State<PowerOfAttorney> createState() => _PowerOfAttorneyState();
}

class _PowerOfAttorneyState extends State<PowerOfAttorney> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
        Provider.of<NotificationProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    Map<String, String> dataToView = {
      'الاسم': 'نايف بن داوود بن صالح العتيق',
      'رقم الهوية': '1014288417',
      'تاريخ الميلاد': '12/11/1976 - 20/11/1396',
      'رقم الهاتف': '0559957083',
      'صفة الوكيل': 'محامي',
    };
    return Scaffold(
      backgroundColor: customColors.primaryH,
      body: Container(
        decoration: BoxDecoration(
          color: !uiProvider.isDarkMode
              ? customColors.secondary
              : customColors.primaryH,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Directionality(
              textDirection:
                  uiProvider.isAr ? TextDirection.ltr : TextDirection.rtl,
              child: Container(
                padding: const EdgeInsets.only(
                    left: 15, right: 15, top: 50, bottom: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        widget.controller.showDrawer();
                      },
                      icon: ValueListenableBuilder<AdvancedDrawerValue>(
                        valueListenable: widget.controller,
                        builder: (_, value, __) {
                          return AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: Semantics(
                              label: 'Menu',
                              onTapHint: 'expand drawer',
                              child: Icon(
                                value.visible ? Icons.clear : Icons.menu,
                                key: ValueKey<bool>(value.visible),
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        localizations.translate('power-of-attorney'),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontFamily: 'santo',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(0),
                padding: const EdgeInsets.only(bottom: 5, left: 30, right: 30),
                decoration: ShapeDecoration(
                  color: customColors.tertiaryBG,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(
                      width: 0.50,
                      color: customColors.tertiaryBG,
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15),
                    ),
                  ),
                ),
                child: Container(
                  margin: const EdgeInsets.only(
                    top: 10,
                  ),
                  child: CustomScrollView(
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const SizedBox(
                              height: 50,
                            ),
                            Text(
                              localizations
                                  .translate('issue_power_of_attorney'),
                              style: TextStyle(
                                color: customColors.primaryText,
                                fontFamily: uiProvider.fontFamily,
                                fontSize: 24,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            // Directionality(
                            //   textDirection: uiProvider.isAr
                            //       ? TextDirection.ltr
                            //       : TextDirection.rtl,
                            //   child: TableView(
                            //     dataTable: dataToView,
                            //     bgColor: !uiProvider.isDarkMode
                            //         ? customColors.secondary
                            //         : customColors.primaryText,
                            //     txtColor: customColors.tertiaryBG,
                            //     title: localizations.translate('attorney_data'),
                            //   ),
                            // ),
                            const SizedBox(
                              height: 20,
                            ),
                            Text(
                              localizations
                                  .translate('power_of_attorney_explanation'),
                              style: TextStyle(
                                color: customColors.primaryText,
                                fontFamily: uiProvider.fontFamily,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    launchUrl(Uri.parse(
                                        "https://new.najiz.sa/applications/landing/e-services/3472d517-7cb4-4cd5-a6bc-2abc9751eea3"));
                                  },
                                  child: Text(
                                    localizations.translate('here'),
                                    style: TextStyle(
                                        color: customColors.primaryText,
                                        fontFamily: uiProvider.fontFamily,
                                        fontSize: 16,
                                        decoration: TextDecoration.underline,
                                        decorationColor:
                                            customColors.primaryText),
                                  ),
                                ),
                                const SizedBox(
                                  width: 3,
                                ),
                                Text(
                                  localizations.translate('or'),
                                  style: TextStyle(
                                      color: customColors.primaryText,
                                      fontFamily: uiProvider.fontFamily,
                                      fontSize: 16,
                                      decoration: TextDecoration.underline,
                                      decorationColor:
                                          customColors.primaryText),
                                ),
                                const SizedBox(
                                  width: 3,
                                ),
                                GestureDetector(
                                  onTap: () {
                                    launchUrl(Uri.parse(
                                        "https://www.youtube.com/embed/St3KeHU4xjs?si=MGHpJupVqBbLuriQ"));
                                  },
                                  child: Text(
                                    localizations.translate('youtube'),
                                    style: TextStyle(
                                        color: customColors.primaryText,
                                        fontFamily: uiProvider.fontFamily,
                                        fontSize: 16,
                                        decoration: TextDecoration.underline,
                                        decorationColor:
                                            customColors.primaryText),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
