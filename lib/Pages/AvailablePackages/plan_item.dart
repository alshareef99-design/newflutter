import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/plans.dart';
import 'package:lsc/Models/subsription.dart';
import 'package:intl/intl.dart' as formats;
import 'package:lsc/Pages/AvailablePackages/subscribe_step_one.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

class PlanItem extends StatefulWidget {
  final Plans plan;
  final SubscriptionPlan? currentPlan;

  const PlanItem({super.key, required this.plan, this.currentPlan});

  @override
  State<PlanItem> createState() => _PlanItemState();
}

class _PlanItemState extends State<PlanItem> {
  Color gold = const Color(0xFFFFD700);
  Color darkSilver = const Color(0xFFA6A6A6);
  Color bronzeColor = const Color(0xFFCD7F32);

  Color getColor(name) {
    switch (name) {
      case "Golden":
        return gold;
      case "الذهبية":
        return gold;

      case "Silver":
        return darkSilver;
      case "الفضية":
        return darkSilver;
      default:
        return bronzeColor;
    }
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
    bool isSamePlane(plan1, plan2) {
      String normalizePlan(String plan) {
        const goldNames = {'Golden', 'gold', 'الذهبية'};
        const silverNames = {'Silver', 'silver', 'الفضية'};

        if (goldNames.contains(plan)) {
          return 'gold';
        }
        if (silverNames.contains(plan)) {
          return 'silver';
        }
        return 'bronze';
      }

      return normalizePlan(plan1) == normalizePlan(plan2);
    }

    Color baseColor = getColor(widget.plan.planName);
    Color textColor =
        baseColor.computeLuminance() > 0.5 ? Colors.black : Colors.white;

    return Directionality(
      textDirection: uiProvider.isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              baseColor.withOpacity(0.95),
              baseColor.withOpacity(0.8),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: Colors.white.withOpacity(0.25),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.1),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            // subtle diagonal highlight
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: 80,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withOpacity(.15),
                      Colors.transparent,
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(28),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        widget.plan.planName,
                        style: TextStyle(
                          color: textColor,
                          fontFamily: uiProvider.fontFamily,
                          fontSize: 26,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    ],
                  ),
                  const SizedBox(
                    height: 18,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        widget.plan.cost.toInt().toString(),
                        style: TextStyle(
                          color: textColor,
                          fontFamily: uiProvider.fontFamily,
                          fontWeight: FontWeight.w800,
                          fontSize: 30,
                        ),
                      ),
                      const SizedBox(
                        width: 6,
                      ),
                      Text(
                        widget.plan.currency,
                        style: TextStyle(
                          color: textColor.withOpacity(.9),
                          fontFamily: uiProvider.fontFamily,
                          fontWeight: FontWeight.w500,
                          fontSize: 18,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "/ Year",
                        style: TextStyle(
                          color: textColor.withOpacity(.85),
                          fontFamily: uiProvider.fontFamily,
                          fontWeight: FontWeight.w400,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  // const SizedBox(
                  //   height: 14,
                  // ),
                  // Row(
                  //   children: [
                  //     Text(
                  //       "${localizations.translate("dashHours")} : ",
                  //       style: TextStyle(
                  //         color: textColor.withOpacity(.9),
                  //         fontFamily: uiProvider.fontFamily,
                  //         fontWeight: FontWeight.w500,
                  //         fontSize: 18,
                  //       ),
                  //     ),
                  //     Text(
                  //       widget.plan.customTotalHrs.toString(),
                  //       style: TextStyle(
                  //         color: textColor.withOpacity(.9),
                  //         fontFamily: uiProvider.fontFamily,
                  //         fontWeight: FontWeight.w700,
                  //         fontSize: 18,
                  //       ),
                  //     ),
                  //   ],
                  // ),
                  const SizedBox(height: 20),
                  // Available services button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        await showModalBottomSheet(
                          context: context,
                          backgroundColor: customColors.primaryBG,
                          isScrollControlled: true,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(24),
                              topRight: Radius.circular(24),
                            ),
                          ),
                          builder: (_) => Container(
                            padding: const EdgeInsets.all(24),
                            height: MediaQuery.of(context).size.height * 0.8,
                            child: SingleChildScrollView(
                              child: Html(
                                data: widget.plan.planRequiries ??
                                    widget.plan.customPlanRequiries ??
                                    "",
                              ),
                            ),
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF607D8B),
                        foregroundColor: Colors.white,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        localizations.translate("availService"),
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: widget.plan.allowed_services
                        .map(
                          (ele) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Icon(
                                  PhosphorIcons.check,
                                  color: customColors.success,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    ele,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: textColor.withOpacity(.95),
                                    ),
                                  ),
                                )
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 24),
                  // Subscribe or current plan date
                  SizedBox(
                    width: double.infinity,
                    child: widget.currentPlan != null &&
                            isSamePlane(widget.currentPlan!.subscriptionPlan,
                                widget.plan.planName)
                        ? OutlinedButton(
                            onPressed: () {},
                            style: OutlinedButton.styleFrom(
                              foregroundColor: textColor,
                              side:
                                  BorderSide(color: textColor.withOpacity(.8)),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(
                              "${localizations.translate("innerEndDate")} : ${formats.DateFormat('dd-MMM-yyyy', uiProvider.isAr ? 'ar' : 'en').format(DateTime.parse(widget.currentPlan!.invoiceEndDate.toString()))}",
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w600),
                            ),
                          )
                        : ElevatedButton(
                            onPressed: widget.currentPlan == null
                                ? () async {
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
                                        final themeColors = Theme.of(ctx)
                                            .extension<AppColors>()!;
                                        return Container(
                                          decoration: BoxDecoration(
                                            color: themeColors.primaryBG,
                                            borderRadius:
                                                const BorderRadius.only(
                                              topLeft: Radius.circular(24),
                                              topRight: Radius.circular(24),
                                            ),
                                          ),
                                          height:
                                              MediaQuery.of(ctx).size.height *
                                                  0.9,
                                          child: SubscribeStepOne(
                                              plan: widget.plan),
                                        );
                                      },
                                    );
                                  }
                                : null, // Disable if a subscription already exists
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  // widget.currentPlan == null
                                  // ?
                                  customColors.secondary
                              // : customColors.secondary.withOpacity(0.5)
                              ,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(
                              localizations.translate("subscribe"),
                              style: const TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.w600),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
