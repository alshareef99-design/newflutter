import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Models/requests.dart';
import 'package:lsc/Pages/Dashboard/services_tabs.dart';
import 'package:lsc/Pages/Dashboard/statics_container.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/noti_provider.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';
import '../../Tunnels/auth.dart';
import '../../Models/subsription.dart';

class Dashboard extends StatefulWidget {
  final AdvancedDrawerController controller;

  const Dashboard({super.key, required this.controller});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  // Key to access the state of ServicesTabs for manual refresh
  final GlobalKey<ServicesTabsState> _servicesTabsKey =
      GlobalKey<ServicesTabsState>();

  Future<void> _handleRefresh() async {
    // Trigger child refreshes (e.g., transactions list)
    await _servicesTabsKey.currentState?.refresh();
    // Refresh subscription data for statics container
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: false);
    final token = userProvider.getToken ?? "";
    if (token.isNotEmpty) {
      try {
        SubscriptionPlan? newPlan =
            await Authorization.getLoggedUserSubscription(token);
        userProvider.updateSubscription(newPlan);
      } catch (_) {
        // Ignore errors silently; statics will remain unchanged
      }
    }
    setState(() {});
  }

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

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: !uiProvider.isDarkMode
              ? customColors.secondary
              : customColors.tertiaryBG,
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
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            localizations.translate('dashWelcome'),
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontFamily: 'santo',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Align(
                          alignment: Alignment.centerRight,
                          child: Text(
                            userProvider.currentUser!.fullName!,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 32,
                              fontFamily: 'santo',
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _handleRefresh,
                color: customColors.secondary,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  children: [
                    Container(
                      margin: const EdgeInsets.all(0),
                      padding:
                          const EdgeInsets.only(bottom: 5, left: 0, right: 0),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: !uiProvider.isDarkMode
                              ? [
                                  customColors.primaryBG,
                                  customColors.secondaryBG
                                ]
                              : [
                                  customColors.primaryH,
                                  customColors.secondaryBG
                                ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(24),
                          topRight: Radius.circular(24),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: customColors.tertiaryText.withOpacity(.15),
                            blurRadius: 10,
                            offset: const Offset(0, -3),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 16),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: StaticsContainer(),
                          ),
                          const SizedBox(height: 10),
                          // Constrain height so inner list can scroll independently
                          SizedBox(
                            height: MediaQuery.of(context).size.height * 0.65,
                            child: ServicesTabs(
                              key: _servicesTabsKey,
                              withSearch: false,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
