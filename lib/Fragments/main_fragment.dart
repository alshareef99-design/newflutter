import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Pages/AvailablePackages/available_packages.dart';
import 'package:lsc/Pages/Dashboard/dashboard.dart';
import 'package:lsc/Pages/Documents/documents.dart';
import 'package:lsc/Pages/Meetings/meetings_page.dart';
import 'package:lsc/Pages/Notifications/notification_center.dart';
import 'package:lsc/Pages/PowerOfAttorney/power_of_attorney.dart';
import 'package:lsc/Pages/PreviousInvoices/previous_invoices.dart';
import 'package:lsc/Pages/Profile/profile.dart';
import 'package:lsc/Pages/Reports/reports.dart';
import 'package:lsc/Pages/SearchServices/search_services.dart';
import 'package:lsc/Pages/Contract/contract.dart';
import 'package:lsc/Providers/notification_service.dart';
import 'package:lsc/Widgets/ui_setting_changer.dart';
import 'package:provider/provider.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:lsc/Pages/Terms/dynamic_terms.dart';
import 'package:lsc/Pages/Contact/contact_us.dart';
import 'package:lsc/Pages/ElectronicDocs/electronic_docs.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lsc/Pages/shorieh_bot_page.dart';
import 'package:lsc/Authentication/login_form.dart';

import '../Models/app_colors.dart';
import '../Providers/app_localizations.dart';
import '../Providers/noti_provider.dart';
import '../Providers/ui_provider.dart';
import '../Providers/user_provider.dart';

class MainFragment extends StatefulWidget {
  final int indexToStart;
  const MainFragment({super.key, this.indexToStart = 0});

  @override
  State<MainFragment> createState() => _MainFragmentState();
}

class _MainFragmentState extends State<MainFragment> {
  final _advancedDrawerController = AdvancedDrawerController();
  int selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    setState(() {
      selectedIndex = widget.indexToStart;
    });

    // Load notifications when the main fragment is initialized
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final notiProvider =
            Provider.of<NotificationProvider>(context, listen: false);
        notiProvider.loadNotifications();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Widget> contents = [
      Dashboard(
        controller: _advancedDrawerController,
      ),
      ShoriehBotPage(
        controller: _advancedDrawerController,
      ),
      PreviousInvoices(
        controller: _advancedDrawerController,
      ),
      Documents(
        controller: _advancedDrawerController,
      ),
      ElectronicDocsPage(
        controller: _advancedDrawerController,
      ),
      SearchServices(
        controller: _advancedDrawerController,
      ),
      MeetingsPage(controller: _advancedDrawerController),
      PowerOfAttorney(
        controller: _advancedDrawerController,
      ),
      AvailablePackages(
        controller: _advancedDrawerController,
      ),
      Reports(
        controller: _advancedDrawerController,
      ),
      Profile(
        controller: _advancedDrawerController,
      ),
      MyContractPage(
        controller: _advancedDrawerController,
      ),
      DynamicTermsPage(
        key: const Key('privacy-policy'),
        controller: _advancedDrawerController,
        termName: 'privacy_policy',
        titleKey: 'privacy-policy',
      ),
      DynamicTermsPage(
        key: const Key('terms-of-use'),
        controller: _advancedDrawerController,
        termName: 'terms_of_use',
        titleKey: 'terms-of-use',
      ),
      DynamicTermsPage(
        key: const Key('sla'),
        controller: _advancedDrawerController,
        termName: 'sla',
        titleKey: 'sla',
      ),
      DynamicTermsPage(
        key: const Key('faqs'),
        controller: _advancedDrawerController,
        termName: 'faqs',
        titleKey: 'faqs',
      ),
      DynamicTermsPage(
        key: const Key('terms-and-conditions'),
        controller: _advancedDrawerController,
        termName: 'terms_and_conditions',
        titleKey: 'terms-and-conditions',
      ),
      ContactUsPage(
        controller: _advancedDrawerController,
      ),
    ];
    final uiProvider = Provider.of<UiProvider>(context);
    final notificationService =
        Provider.of<NotificationProvider>(context, listen: false)
            .notificationService;
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: false);

    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor:
            uiProvider.isDarkMode ? customColors.primaryH : LogosColor,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    bool isAR = uiProvider.isAr;
    return AdvancedDrawer(
      backdrop: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: uiProvider.isDarkMode
                ? [
                    customColors.secondary.withOpacity(.9),
                    customColors.secondaryBG.withOpacity(.7),
                  ]
                : [
                    customColors.secondary.withOpacity(0.9),
                    Colors.white.withOpacity(0.8),
                  ],
            stops: uiProvider.isDarkMode ? [0.1, 0.7] : [0.1, 0.7],
          ),
        ),
      ),
      controller: _advancedDrawerController,
      animationCurve: Curves.easeInOut,
      animationDuration: const Duration(milliseconds: 300),
      animateChildDecoration: true,
      rtlOpening: isAR,
      disabledGestures: false,
      childDecoration: BoxDecoration(
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: customColors.primarySh,
            blurRadius: 0.0,
          ),
        ],
        borderRadius: const BorderRadius.all(Radius.circular(16)),
      ),
      drawer: SafeArea(
        child: ListTileTheme(
          textColor: customColors.primaryText,
          iconColor: customColors.primaryText,
          child: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              GestureDetector(
                onTap: () {
                  uiProvider.setThemeMode(
                      uiProvider.isDarkMode ? ThemeMode.light : ThemeMode.dark);
                },
                child: Container(
                  width: 135,
                  height: 135,
                  margin: const EdgeInsets.only(
                    top: 24.0,
                    bottom: 30.0,
                  ),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: uiProvider.isDarkMode
                        ? Colors.white.withOpacity(.8)
                        : Colors.white.withOpacity(0.4),
                    shape: BoxShape.circle,
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 10,
                      )
                    ],
                  ),
                  child: isAR
                      ? Image.asset(
                          'assets/Images/logo_ar.png',
                        )
                      : Image.asset(
                          'assets/Images/logo_eng.png',
                        ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 0;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.gauge_fill),
                        title: Text(localizations.translate('dashboard')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 1;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.chat_fill),
                        title: Text(localizations.translate('shorieh_bot') ??
                            'Shorieh Bot'),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 2;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(
                            PhosphorIcons.currency_circle_dollar_fill),
                        title:
                            Text(localizations.translate('previous-invoices')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 3;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.files_fill),
                        title: Text(localizations.translate('documents')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 4;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.files_fill),
                        title:
                            Text(localizations.translate('electronic-files')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 5;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading:
                            const Icon(PhosphorIcons.chat_circle_text_fill),
                        title: Text(localizations.translate('services')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 6;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.video_camera_fill),
                        title: Text(localizations.translate('meetings')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 7;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.handshake),
                        title:
                            Text(localizations.translate('power-of-attorney')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 8;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.package),
                        title:
                            Text(localizations.translate('available-packages')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 9;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.chart_pie_slice_fill),
                        title: Text(localizations.translate('report')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 10;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.user_circle_fill),
                        title: Text(localizations.translate('profile')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 11;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.file_text_fill),
                        title: Text(localizations.translate('my-contract')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 12;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.shield_check_fill),
                        title: Text(localizations.translate('privacy-policy')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 13;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.note_fill),
                        title: Text(localizations.translate('terms-of-use')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 14;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.users_three_fill),
                        title: Text(localizations.translate('sla')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 15;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.question_fill),
                        title: Text(localizations.translate('faqs')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 16;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.file_text),
                        title: Text(
                            localizations.translate('terms-and-conditions')),
                      ),
                      ListTile(
                        onTap: () {
                          setState(() {
                            selectedIndex = 17;
                            _advancedDrawerController.hideDrawer();
                          });
                        },
                        leading: const Icon(PhosphorIcons.headset_fill),
                        title: Text(localizations.translate('contact-us')),
                      ),
                      ListTile(
                        onTap: () async {
                          final prefs = await SharedPreferences.getInstance();
                          if (isAR) {
                            await prefs.setString('language', 'en');
                            uiProvider.changeLanguage(const Locale('en'));
                          } else {
                            await prefs.setString('language', 'ar');
                            uiProvider.changeLanguage(const Locale('ar'));
                          }
                          _advancedDrawerController.hideDrawer();
                        },
                        leading: const Icon(PhosphorIcons.globe),
                        title: Text(isAR ? 'English' : 'عربي'),
                      ),
                      const SizedBox(
                        height: 15,
                      ),
                      SizedBox(
                        child: ListTile(
                          onTap: () async {
                            // Reset notifications directly
                            final notiProvider =
                                Provider.of<NotificationProvider>(context,
                                    listen: false);
                            notiProvider.resetNotifications();

                            userProvider.logout();

                            // Navigate to login screen and clear the stack
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                  builder: (_) => const LoginForm()),
                              (Route<dynamic> route) => false,
                            );
                          },
                          leading: const Icon(PhosphorIcons.sign_out_fill),
                          title: Text(localizations.translate('sign-out')),
                        ),
                      ),
                      SizedBox(
                        child: ListTile(
                          onTap: () async {
                            var a = await showModalBottomSheet(
                              context: context,
                              backgroundColor: customColors.secondaryBG,
                              elevation: 2,
                              isScrollControlled: true,
                              shape: const RoundedRectangleBorder(
                                side: BorderSide(
                                  width: 0.50,
                                  color: Color(0x14344054),
                                ),
                                borderRadius: BorderRadius.only(
                                  topRight: Radius.circular(21),
                                  topLeft: Radius.circular(21),
                                ),
                              ),
                              builder: (BuildContext context) {
                                return Container(
                                  color: Colors.transparent,
                                  height:
                                      MediaQuery.of(context).size.height * .8,
                                  width: MediaQuery.of(context).size.width,
                                  child: const NotificationCenter(),
                                );
                              },
                            );
                          },
                          leading: Stack(clipBehavior: Clip.none, children: [
                            Icon(
                              PhosphorIcons.bell_fill,
                              color: customColors.warning,
                            ),
                            Consumer<NotificationProvider>(
                              builder: (context, notiProvider, child) {
                                final unreadCount = notiProvider.unreadCount;
                                return Positioned(
                                  top: -5,
                                  right: 0,
                                  child: unreadCount > 0
                                      ? Container(
                                          padding: const EdgeInsets.all(3),
                                          decoration: BoxDecoration(
                                            color: customColors.danger,
                                            shape: BoxShape.circle,
                                          ),
                                          child: Text(
                                            unreadCount.toString(),
                                            style: const TextStyle(
                                              fontSize: 10,
                                              color: Colors.white,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        )
                                      : const SizedBox(),
                                );
                              },
                            ),
                          ]),
                          title: Text(
                            localizations.translate('notifications'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      child: contents[selectedIndex],
    );
  }
}
