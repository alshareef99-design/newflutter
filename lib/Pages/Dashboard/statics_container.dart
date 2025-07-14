import 'package:flutter/material.dart';
import 'package:lsc/Helper/utilities.dart';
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

    // Total vs remaining values for each category
    int totalConsultationHrs = userProvider.isSubscribed
        ? userProvider.currentUserPlan!.consultationHrs
        : 0;
    int remainingConsultationHrs = userProvider.isSubscribed
        ? userProvider.currentUserPlan!.remainingConsultationHrs
        : 0;

    int totalCasesHrs =
        userProvider.isSubscribed ? userProvider.currentUserPlan!.casesHrs : 0;
    int remainingCasesHrs = userProvider.isSubscribed
        ? userProvider.currentUserPlan!.remainingCasesHrs
        : 0;

    // For the progress bar flex values we want the sum of the four numbers
    int barTotal = totalConsultationHrs +
        remainingConsultationHrs +
        totalCasesHrs +
        remainingCasesHrs;
    int flex(int value) => barTotal != 0 ? (value / barTotal * 100).toInt() : 1;

    // Colors
    const Color consultationColor = Color(0xFF16CF85); // green
    const Color casesColor = Color(0xFFE02F46); // red
    final Color consultationRemainingColor =
        consultationColor.withOpacity(0.35);
    final Color casesRemainingColor = casesColor.withOpacity(0.35);

    double lFontSize = 9;
    double fontSize = 16;
    return Directionality(
      textDirection: uiProvider.isAr ? TextDirection.ltr : TextDirection.rtl,
      child: Container(
          decoration: BoxDecoration(
            gradient: getCardGradient(context),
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
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.end,
              //   children: [
              //     Text(
              //       '($totalHours)',
              //       textAlign: TextAlign.right,
              //       style: TextStyle(
              //         color: customColors.primaryText,
              //         fontSize: 16,
              //         fontWeight: FontWeight.w600,
              //         letterSpacing: 0.15,
              //       ),
              //     ),
              //     const SizedBox(
              //       width: 5,
              //     ),
              //     Text(
              //       localizations.translate('dashHours'),
              //       textAlign: TextAlign.right,
              //       style: TextStyle(
              //         color: customColors.primaryText,
              //         fontSize: 16,
              //         fontWeight: FontWeight.w600,
              //         letterSpacing: 0.15,
              //       ),
              //     )
              //   ],
              // ),
              // const SizedBox(
              //   height: 16,
              // ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    flex: flex(totalConsultationHrs),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: Container(
                        height: 8,
                        color: consultationColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Flexible(
                    flex: flex(remainingConsultationHrs),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: Container(
                        height: 8,
                        color: consultationRemainingColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Flexible(
                    flex: flex(totalCasesHrs),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: Container(
                        height: 8,
                        color: casesColor,
                      ),
                    ),
                  ),
                  const SizedBox(width: 3),
                  Flexible(
                    flex: flex(remainingCasesHrs),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: Container(
                        height: 8,
                        color: casesRemainingColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              // ROW 1: Total hours (consultation + cases)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatColumn(
                    label: localizations.translate('dashConsultation'),
                    value: totalConsultationHrs,
                    dotColor: consultationColor,
                    labelColor: customColors.primaryText,
                  ),
                  _buildStatColumn(
                    label: localizations.translate('dashCases'),
                    value: totalCasesHrs,
                    dotColor: casesColor,
                    labelColor: customColors.primaryText,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              // ROW 2: Remaining hours (consultation + cases)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatColumn(
                    label: localizations.translate('dashRemainingConsultation'),
                    value: remainingConsultationHrs,
                    dotColor: consultationRemainingColor,
                    labelColor: customColors.primaryText,
                  ),
                  _buildStatColumn(
                    label: localizations.translate('dashRemainingCases'),
                    value: remainingCasesHrs,
                    dotColor: casesRemainingColor,
                    labelColor: customColors.primaryText,
                  ),
                ],
              ),
              // const SizedBox(height: 16),
              // ROW 3: Progress bar
              // Row(
              //   mainAxisAlignment: MainAxisAlignment.center,
              //   children: [
              //     Flexible(
              //       flex: flex(totalConsultationHrs),
              //       child: ClipRRect(
              //         borderRadius: BorderRadius.circular(40),
              //         child: Container(
              //           height: 8,
              //           color: consultationColor,
              //         ),
              //       ),
              //     ),
              //     const SizedBox(width: 3),
              //     Flexible(
              //       flex: flex(remainingConsultationHrs),
              //       child: ClipRRect(
              //         borderRadius: BorderRadius.circular(40),
              //         child: Container(
              //           height: 8,
              //           color: consultationRemainingColor,
              //         ),
              //       ),
              //     ),
              //     const SizedBox(width: 3),
              //     Flexible(
              //       flex: flex(totalCasesHrs),
              //       child: ClipRRect(
              //         borderRadius: BorderRadius.circular(40),
              //         child: Container(
              //           height: 8,
              //           color: casesColor,
              //         ),
              //       ),
              //     ),
              //     const SizedBox(width: 3),
              //     Flexible(
              //       flex: flex(remainingCasesHrs),
              //       child: ClipRRect(
              //         borderRadius: BorderRadius.circular(40),
              //         child: Container(
              //           height: 8,
              //           color: casesRemainingColor,
              //         ),
              //       ),
              //     ),
              //   ],
              // ),
            ],
          )),
    );
  }

  Widget _buildStatColumn(
      {required String label,
      required int value,
      required Color dotColor,
      required Color labelColor}) {
    double lFontSize = 9;
    double fontSize = 16;
    return Column(
      children: [
        Row(
          children: [
            Text(
              label,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: labelColor,
                fontSize: lFontSize,
                fontWeight: FontWeight.w500,
                letterSpacing: 0.50,
              ),
            ),
            const SizedBox(width: 5),
            Container(
              width: 12,
              height: 12,
              decoration: ShapeDecoration(
                color: dotColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(100),
                ),
              ),
            ),
          ],
        ),
        Text(
          value.toString(),
          textAlign: TextAlign.right,
          style: TextStyle(
            color: labelColor,
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.15,
          ),
        ),
      ],
    );
  }
}
