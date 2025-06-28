import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/plans.dart';
import 'package:lsc/Models/subsription.dart';
import 'package:lsc/Pages/AvailablePackages/plan_item.dart';
import 'package:lsc/Pages/AvailablePackages/subscribe_step_one.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';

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

  Future<void> syncPlans() async {
    setState(() {
      isLoading = true;
    });
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      String token = prefs.getString("token") ?? "";
      List<Plans> plans = await OtherApis.getAllPlans();
      dynamic currentPlan =
          await Authorization.getLoggedUserSubscription(token);
      setState(() {
        isLoading = false;
        allPlans = plans;
        if (currentPlan != null) {
          currentPlan = currentPlan;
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
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [customColors.primaryBG, customColors.secondaryBG],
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
                      : RefreshIndicator(
                          onRefresh: syncPlans,
                          color: customColors.secondary,
                          child: allPlans.isEmpty
                              ? ListView(
                                  physics:
                                      const AlwaysScrollableScrollPhysics(),
                                  children: [
                                    SizedBox(
                                      height:
                                          MediaQuery.of(context).size.height *
                                              .5,
                                      child: Center(
                                        child: Text(
                                          "No Data",
                                          style: TextStyle(
                                              color: customColors.primaryText),
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : ListView.builder(
                                  scrollDirection: Axis.vertical,
                                  itemCount: allPlans.length,
                                  cacheExtent: 9999,
                                  padding: const EdgeInsets.only(top: 4),
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                    return GestureDetector(
                                      onTap: () async {
                                        await showModalBottomSheet(
                                          context: context,
                                          isScrollControlled: true,
                                          backgroundColor: Colors.transparent,
                                          shape: const RoundedRectangleBorder(
                                            borderRadius: BorderRadius.only(
                                              topLeft: Radius.circular(24),
                                              topRight: Radius.circular(24),
                                            ),
                                          ),
                                          builder: (ctx) {
                                            return Padding(
                                              padding: EdgeInsets.only(
                                                bottom: MediaQuery.of(ctx)
                                                    .viewInsets
                                                    .bottom,
                                              ),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: customColors.primaryBG,
                                                  borderRadius:
                                                      const BorderRadius.only(
                                                    topLeft:
                                                        Radius.circular(24),
                                                    topRight:
                                                        Radius.circular(24),
                                                  ),
                                                ),
                                                height: MediaQuery.of(ctx)
                                                        .size
                                                        .height *
                                                    0.9,
                                                child: SubscribeStepOne(
                                                  plan: allPlans[index],
                                                ),
                                              ),
                                            );
                                          },
                                        );
                                      },
                                      child: PlanItem(
                                        plan: allPlans[index],
                                        currentPlan: currentPlan,
                                      )
                                          .animate(
                                              delay: Duration(
                                                  milliseconds: 80 * index))
                                          .fade(duration: 400.ms)
                                          .slideY(
                                              begin: 0.1,
                                              curve: Curves.easeOut),
                                    );
                                  },
                                ),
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
