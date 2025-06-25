import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/plans.dart';
import 'package:lsc/Models/subsription.dart';
import 'package:lsc/Pages/AvailablePackages/plan_item.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AvailablePackages extends StatefulWidget {
  final AdvancedDrawerController controller;

  const AvailablePackages({super.key, required this.controller});

  @override
  State<AvailablePackages> createState() => _AvailablePackagesState();
}

class _AvailablePackagesState extends State<AvailablePackages> {
  bool isLoading = false;
  List<Plans> allPlans = [];
  SubscriptionPlan? currentPlan;

  syncPlans() async {
    setState(() {
      isLoading = true;
    });
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = await prefs.getString("token") ?? "";
      List<Plans> _plans = await OtherApis.getAllPlans();
      dynamic _currentPlan =
          await Authorization.getLoggedUserSubscription(token);
      setState(() {
        isLoading = false;
        allPlans = _plans;
        if(_currentPlan != null){
          currentPlan = _currentPlan;
        }
      });
    } catch (ex) {
      print(ex);
    }
  }

  @override
  void initState() {
    super.initState();
    syncPlans();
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
                        localizations.translate('available-packages'),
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
                padding: const EdgeInsets.only(bottom: 5),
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
                  child: isLoading
                      ? Center(
                          child: CircularProgressIndicator(
                            color: customColors.primaryText,
                          ),
                        )
                      : allPlans.isEmpty
                          ? Center(
                              child: Text(
                                "No Data",
                                style: TextStyle(
                                  color: customColors.primaryText,
                                ),
                              ),
                            )
                          : ListView.builder(
                              scrollDirection: Axis.vertical,
                              itemCount: allPlans.length,
                              cacheExtent: 9999,
                              padding: const EdgeInsets.all(0),
                              itemBuilder: (BuildContext context, int index) {
                                return GestureDetector(
                                  onTap: () async {},
                                  child: PlanItem(
                                    plan: allPlans[index],
                                    currentPlan: currentPlan,
                                  ),
                                );
                              },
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
