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
import 'package:intl/intl.dart' as formats;

class AvailablePackages extends StatefulWidget {
  final AdvancedDrawerController controller;

  const AvailablePackages({super.key, required this.controller});

  @override
  State<AvailablePackages> createState() => _AvailablePackagesState();

  // Allow external widgets to trigger plans refresh
  static void refreshPackages() {
    _AvailablePackagesState.refreshPlans();
  }
}

class _AvailablePackagesState extends State<AvailablePackages> {
  static _AvailablePackagesState? _instance;
  static void refreshPlans() {
    _instance?.syncPlans();
  }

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
      SubscriptionPlan? fetchedCurrentPlan =
          await Authorization.getLoggedUserSubscription(token);
      setState(() {
        isLoading = false;
        allPlans = plans;
        currentPlan = fetchedCurrentPlan;
      });
    } catch (ex) {
      print(ex);
    }
  }

  @override
  void initState() {
    super.initState();
    _instance = this;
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
            if (currentPlan != null)
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: _CurrentBundleBanner(
                  plan: currentPlan!,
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
                                      onTap: (currentPlan == null ||
                                              (currentPlan!
                                                          .remainingConsultationHrs ==
                                                      0 &&
                                                  currentPlan!
                                                          .remainingCasesHrs ==
                                                      0))
                                          ? () async {
                                              await showModalBottomSheet(
                                                context: context,
                                                isScrollControlled: true,
                                                backgroundColor:
                                                    Colors.transparent,
                                                shape:
                                                    const RoundedRectangleBorder(
                                                  borderRadius:
                                                      BorderRadius.only(
                                                    topLeft:
                                                        Radius.circular(24),
                                                    topRight:
                                                        Radius.circular(24),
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
                                                        color: customColors
                                                            .primaryBG,
                                                        borderRadius:
                                                            const BorderRadius
                                                                .only(
                                                          topLeft:
                                                              Radius.circular(
                                                                  24),
                                                          topRight:
                                                              Radius.circular(
                                                                  24),
                                                        ),
                                                      ),
                                                      height: MediaQuery.of(ctx)
                                                              .size
                                                              .height *
                                                          0.9,
                                                      child: SubscribeStepOne(
                                                          plan:
                                                              allPlans[index]),
                                                    ),
                                                  );
                                                },
                                              );
                                            }
                                          : null, // Disable tap if user still has remaining hours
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

// Helper widget to display the current bundle information
class _CurrentBundleBanner extends StatelessWidget {
  final SubscriptionPlan plan;
  const _CurrentBundleBanner({super.key, required this.plan});

  Color _getPlanColor(String name) {
    switch (name) {
      case "Golden":
      case "الذهبية":
        return const Color(0xFFFFD700);
      case "Silver":
      case "الفضية":
        return const Color(0xFFA6A6A6);
      default:
        return const Color(0xFFCD7F32); // Bronze
    }
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final Color baseColor = _getPlanColor(plan.subscriptionPlan);
    final Color textColor =
        baseColor.computeLuminance() > 0.5 ? Colors.black : Colors.white;
    final String formattedStartDate =
        formats.DateFormat('dd-MMM-yyyy', uiProvider.isAr ? 'ar' : 'en')
            .format(plan.invoiceStartDate);

    return Container(
      decoration: BoxDecoration(
        color: baseColor.withOpacity(0.9),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            "${localizations.translate('currBund')} ${localizations.translate(plan.subscriptionPlan)}",
            style: TextStyle(
              color: textColor,
              fontWeight: FontWeight.w700,
              fontSize: 18,
              fontFamily: uiProvider.fontFamily,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            "${localizations.translate('innerSubDate')} : $formattedStartDate",
            style: TextStyle(
              color: textColor.withOpacity(.9),
              fontWeight: FontWeight.w500,
              fontSize: 15,
              fontFamily: uiProvider.fontFamily,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
