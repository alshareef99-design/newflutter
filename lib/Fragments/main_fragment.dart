import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Pages/AvailablePackages/available_packages.dart';
import 'package:lsc/Pages/Dashboard/dashboard.dart';
import 'package:lsc/Pages/Dashboard/services_screen.dart';
import 'package:lsc/Pages/Documents/documents.dart';
import 'package:lsc/Pages/Meetings/meetings_page.dart';
import 'package:lsc/Pages/Notifications/notification_center.dart';
import 'package:lsc/Pages/PowerOfAttorney/power_of_attorney.dart';
import 'package:lsc/Pages/PreviousInvoices/previous_invoices.dart';
import 'package:lsc/Pages/Profile/more_page.dart';
import 'package:lsc/Pages/Profile/profile.dart';
import 'package:lsc/Pages/Reports/reports.dart';
import 'package:lsc/Pages/SearchServices/search_services.dart';
import 'package:lsc/Pages/Contract/contract.dart';
import 'package:lsc/Providers/notification_service.dart';
import 'package:lsc/Widgets/svg_view.dart';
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
      ServicesScreen(),
      MeetingsPage(controller: _advancedDrawerController),
      ProfileScreen(),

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

     /* SearchServices(
        controller: _advancedDrawerController,
      ),*/

      PowerOfAttorney(
        controller: _advancedDrawerController,
      ),
      AvailablePackages(
        controller: _advancedDrawerController,
      ),
      Reports(
        controller: _advancedDrawerController,
      ),
     // ProfileScreen(),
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
        statusBarColor: Colors.transparent/*uiProvider.isDarkMode ? customColors.primaryH : LogosColor*/,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    bool isAR = uiProvider.isAr;
    return Scaffold(body: contents[selectedIndex],

      bottomNavigationBar: BottomNavigationBar(
        selectedFontSize: 18,
        unselectedFontSize:18 ,
        elevation: 10,

        currentIndex: selectedIndex.clamp(0, 3),
        onTap: (index) {
          setState(() {
            selectedIndex = index;
          });
        },
        type: BottomNavigationBarType.fixed,
        //unselectedLabelStyle: TextStyle(color: customColors.primaryBG),

        selectedItemColor: customColors.secondary,
        unselectedItemColor: customColors.secondary.withAlpha(150),
        backgroundColor: Colors.white,
        iconSize: 30,
        items:  [
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.all(8.0),
              child: SvgView('home',color:customColors.secondary.withAlpha(150),),
            ),
            activeIcon: Padding(
              padding: EdgeInsets.all(8.0),
              child: SvgView('home_selected',),
            ),
            label: "home".tr,
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.all(8.0),
              child: SvgView('orders',color:customColors.secondary.withAlpha(150),),
            ),
            activeIcon: Padding(
              padding: EdgeInsets.all(8.0),
              child: SvgView('orders_selected'),

            ),
            label: "orders".tr,
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.all(8.0),
              child: SvgView('calendar',color:customColors.secondary.withAlpha(150),),
            ),
            activeIcon: Padding(
              padding: EdgeInsets.all(8.0),
              child: SvgView('calendar_selected'),
            ),
            label: "dates".tr,
          ),
          BottomNavigationBarItem(
            icon: Padding(
              padding: EdgeInsets.all(8.0),
              child: SvgView('more',color:customColors.secondary.withAlpha(150),),
            ),
            activeIcon: Padding(
              padding: EdgeInsets.all(8.0),
              child: SvgView('more_selected'),
            ),
            label: "more".tr,
          ),
        ],
      ),

    );
  }

}
