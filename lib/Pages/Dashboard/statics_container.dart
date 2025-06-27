import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/noti_provider.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';

class StaticsContainer extends StatefulWidget {
  const StaticsContainer({super.key});

  @override
  State<StaticsContainer> createState() => _StaticsContainerState();
}

class _StaticsContainerState extends State<StaticsContainer> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
        Provider.of<NotificationProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    int totalHours = userProvider.isSubscribed
        ? userProvider.currentUserPlan!.totalHours
        : 0;
    int consultationHrs = userProvider.isSubscribed
        ? userProvider.currentUserPlan!.remainingConsultationHrs
        : 0;
    int casesHrs = userProvider.isSubscribed
        ? userProvider.currentUserPlan!.remainingCasesHrs
        : 0;
    int legalServicesHrs = userProvider.isSubscribed
        ? userProvider.currentUserPlan!.remainingLegalServicesHrs
        : 0;
    double lFontSize = 9;
    double fontSize = 16;
    return Directionality(
      textDirection: uiProvider.isAr ? TextDirection.ltr : TextDirection.rtl,
      child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: !uiProvider.isDarkMode
                  ? [customColors.secondaryBG, customColors.tertiaryBG]
                  : [
                      customColors.secondaryBG.withOpacity(.25),
                      customColors.secondaryBG.withOpacity(.15)
                    ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: customColors.tertiaryText.withOpacity(.25),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '($totalHours)',
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: customColors.primaryText,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.15,
                    ),
                  ),
                  const SizedBox(
                    width: 5,
                  ),
                  Text(
                    localizations.translate('dashHours'),
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: customColors.primaryText,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.15,
                    ),
                  )
                ],
              ),
              const SizedBox(
                height: 16,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    flex: totalHours != 0
                        ? (consultationHrs / totalHours * 100).toInt()
                        : 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: Container(
                        height: 8,
                        color: const Color(0xFF16CF85),
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 3,
                  ),
                  Flexible(
                    flex: totalHours != 0
                        ? (casesHrs / totalHours * 100).toInt()
                        : 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: Container(
                        height: 8,
                        color: const Color(0xFFE02F46),
                      ),
                    ),
                  ),
                  const SizedBox(
                    width: 3,
                  ),
                  Flexible(
                    flex: totalHours != 0
                        ? (legalServicesHrs / totalHours * 100).toInt()
                        : 1,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: Container(
                        height: 8,
                        color: const Color(0xFF2F68EE),
                      ),
                    ),
                  )
                ],
              ),
              const SizedBox(
                height: 16,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            localizations.translate('dashConsultation'),
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: customColors.primaryText,
                              fontSize: lFontSize,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.50,
                            ),
                          ),
                          const SizedBox(
                            width: 5,
                          ),
                          Container(
                            width: 12,
                            height: 12,
                            decoration: ShapeDecoration(
                              color: const Color(0xFF16CF85),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(100),
                              ),
                            ),
                          )
                        ],
                      ),
                      Text(
                        consultationHrs.toString(),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: customColors.primaryText,
                          fontSize: fontSize,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.15,
                        ),
                      )
                    ],
                  ),
                  Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            localizations.translate('dashCases'),
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: customColors.primaryText,
                              fontSize: lFontSize,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.50,
                            ),
                          ),
                          const SizedBox(
                            width: 5,
                          ),
                          Container(
                            width: 12,
                            height: 12,
                            decoration: ShapeDecoration(
                              color: const Color(0xFFE02F46),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(100),
                              ),
                            ),
                          )
                        ],
                      ),
                      Text(
                        casesHrs.toString(),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: customColors.primaryText,
                          fontSize: fontSize,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.15,
                        ),
                      )
                    ],
                  ),
                  Column(
                    children: [
                      Row(
                        children: [
                          Text(
                            localizations.translate('dashLegalServices'),
                            textAlign: TextAlign.right,
                            style: TextStyle(
                              color: customColors.primaryText,
                              fontSize: lFontSize,
                              fontWeight: FontWeight.w500,
                              letterSpacing: 0.50,
                            ),
                          ),
                          const SizedBox(
                            width: 5,
                          ),
                          Container(
                            width: 12,
                            height: 12,
                            decoration: ShapeDecoration(
                              color: const Color(0xFF2F68EE),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(100),
                              ),
                            ),
                          )
                        ],
                      ),
                      Text(
                        legalServicesHrs.toString(),
                        textAlign: TextAlign.right,
                        style: TextStyle(
                          color: customColors.primaryText,
                          fontSize: fontSize,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.15,
                        ),
                      )
                    ],
                  ),
                ],
              )
            ],
          )),
    );
  }
}
