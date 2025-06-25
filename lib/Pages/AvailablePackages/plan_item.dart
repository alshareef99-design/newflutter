import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/plans.dart';
import 'package:lsc/Models/subsription.dart';
import 'package:intl/intl.dart' as formats;
import 'package:lsc/Pages/AvailablePackages/subscribe_step_one.dart';
import 'package:lsc/Pages/AvailablePackages/subscribe_step_two.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:provider/provider.dart';

class PlanItem extends StatefulWidget {
  final Plans plan;
  final SubscriptionPlan? currentPlan;

  const PlanItem({super.key, required this.plan, this.currentPlan});

  @override
  State<PlanItem> createState() => _PlanItemState();
}

class _PlanItemState extends State<PlanItem> {
  Color gold = Color(0xFFFFD700);
  Color darkSilver = Color(0xFFA6A6A6);
  Color bronzeColor = Color(0xFFCD7F32);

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

    return Directionality(
      textDirection: uiProvider.isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Card(
        elevation: 2,
        color: getColor(widget.plan.planName),
        child: Container(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    widget.plan.planName,
                    style: TextStyle(
                      color: Colors.black,
                      fontFamily: uiProvider.fontFamily,
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                    ),
                  )
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    widget.plan.cost.toInt().toString(),
                    style: TextStyle(
                      color: Colors.black.withOpacity(.9),
                      fontFamily: uiProvider.fontFamily,
                      fontWeight: FontWeight.w600,
                      fontSize: 22,
                    ),
                  ),
                  const SizedBox(
                    width: 8,
                  ),
                  Text(
                    widget.plan.currency,
                    style: TextStyle(
                      color: Colors.black.withOpacity(.9),
                      fontFamily: uiProvider.fontFamily,
                      fontWeight: FontWeight.w400,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    "/ Year",
                    style: TextStyle(
                      color: Colors.black.withOpacity(.9),
                      fontFamily: uiProvider.fontFamily,
                      fontWeight: FontWeight.w400,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              Row(
                children: [
                  Text(
                    "${localizations.translate("dashHours")} : ",
                    style: TextStyle(
                      color: Colors.black.withOpacity(.9),
                      fontFamily: uiProvider.fontFamily,
                      fontWeight: FontWeight.w400,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    widget.plan.customTotalHrs.toString(),
                    style: TextStyle(
                      color: Colors.black.withOpacity(.9),
                      fontFamily: uiProvider.fontFamily,
                      fontWeight: FontWeight.w400,
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
              const SizedBox(
                height: 10,
              ),
              DefaultButton(
                text: localizations.translate("availService"),
                onTap: () async {
                  var a = await showModalBottomSheet(
                    context: context,
                    backgroundColor: customColors.primaryText,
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
                        height: MediaQuery.of(context).size.height * .8,
                        width: MediaQuery.of(context).size.width,
                        child: Directionality(
                          textDirection: TextDirection.rtl,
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
                  );
                },
                btnColor: const Color(0xFF607D8B),
                btnSHColor: Colors.transparent,
              ),
              const SizedBox(
                height: 10,
              ),
              ...widget.plan.allowed_services.map(
                (ele) => Row(
                  children: [
                    Icon(
                      PhosphorIcons.check,
                      color: customColors.success,
                    ),
                    const SizedBox(
                      width: 5,
                    ),
                    Text(
                      ele,
                      style: const TextStyle(fontSize: 16),
                    )
                  ],
                ),
              ),
              const SizedBox(
                height: 20,
              ),
              widget.currentPlan != null &&
                      isSamePlane(widget.currentPlan!.subscriptionPlan,
                          widget.plan.planName)
                  ? DefaultButton(
                      text:
                          "${localizations.translate("innerEndDate")} : ${formats.DateFormat(
                        'dd-MMM-yyyy',
                        uiProvider.isAr ? 'ar' : 'en',
                      ).format(
                        DateTime.parse(
                          widget.currentPlan!.invoiceEndDate.toString(),
                        ),
                      )}",
                      onTap: () {},
                      btnColor: customColors.secondary,
                      btnSHColor: Colors.transparent,
                    )
                  : DefaultButton(
                      text: localizations.translate("subscribe"),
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
                              height: MediaQuery.of(context).size.height * .85,
                              width: MediaQuery.of(context).size.width,
                              child: SubscribeStepOne(
                                PlanName: widget.plan.planName,
                              ),
                            );
                          },
                        );
                        if (a != null) {
                          if (a != false) {
                            var stepTwo = await showModalBottomSheet(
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
                                      MediaQuery.of(context).size.height * .40,
                                  width: MediaQuery.of(context).size.width,
                                  child: SubscribeStepTwo(
                                    otp: a,
                                    PlanName: widget.plan.planName,
                                  ),
                                );
                              },
                            );
                          }
                        }
                      },
                      btnColor: customColors.secondary,
                      btnSHColor: Colors.transparent,
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
