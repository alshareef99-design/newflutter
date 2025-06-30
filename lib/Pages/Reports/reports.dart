import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:graphic/graphic.dart';
import 'package:lsc/Pages/Dashboard/statics_container.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/noti_provider.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';

class Reports extends StatefulWidget {
  final AdvancedDrawerController controller;

  const Reports({super.key, required this.controller});

  @override
  State<Reports> createState() => _ReportsState();
}

class _ReportsState extends State<Reports> {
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
    var roseData = [
      // {
      //   'value': legalServicesHrs,
      //   'name': localizations.translate('dashLegalServices')
      // },
      {'value': casesHrs, 'name': localizations.translate('dashCases')},
      {
        'value': consultationHrs,
        'name': localizations.translate('dashConsultation')
      },
    ];
    final basicData = [
      {
        'genre': localizations.translate('dashHours'),
        'sold': legalServicesHrs + casesHrs + consultationHrs
      },
      // {
      //   'genre': localizations.translate('dashLegalServices'),
      //   'sold': legalServicesHrs
      // },
      {'genre': localizations.translate('dashCases'), 'sold': casesHrs},
      {
        'genre': localizations.translate('dashConsultation'),
        'sold': consultationHrs
      },
    ];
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
                        localizations.translate('report'),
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
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: StaticsContainer(),
                        )
                            .animate()
                            .fade(duration: 400.ms)
                            .moveY(begin: 0.05, curve: Curves.easeOut),
                        const SizedBox(height: 10),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: customColors.tertiaryBG,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 12,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          height: 220,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Chart(
                              data: basicData,
                              variables: {
                                'genre': Variable(
                                  accessor: (Map map) => map['genre'] as String,
                                ),
                                'sold': Variable(
                                  accessor: (Map map) => map['sold'] as num,
                                ),
                              },
                              marks: [
                                IntervalMark(
                                  label: LabelEncode(
                                    encoder: (tuple) => Label(
                                      tuple['sold'].toString(),
                                    ),
                                  ),
                                  elevation: ElevationEncode(
                                    value: 0,
                                    updaters: {
                                      'tap': {true: (_) => 5},
                                    },
                                  ),
                                  color: ColorEncode(
                                    value: Defaults.primaryColor,
                                    updaters: {
                                      'tap': {
                                        false: (color) => color.withAlpha(100)
                                      }
                                    },
                                  ),
                                )
                              ],
                              axes: [
                                Defaults.horizontalAxis,
                                Defaults.verticalAxis,
                              ],
                              selections: {'tap': PointSelection(dim: Dim.x)},
                              tooltip: TooltipGuide(
                                textStyle: const TextStyle(
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              crosshair: CrosshairGuide(),
                            ),
                          ),
                        )
                            .animate(delay: 200.ms)
                            .fade(duration: 400.ms)
                            .moveY(begin: 0.05, curve: Curves.easeOut),
                        const SizedBox(height: 24),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: customColors.tertiaryBG,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Colors.black12,
                                blurRadius: 12,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          height: 230,
                          child: Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Chart(
                              data: roseData,
                              variables: {
                                'name': Variable(
                                  accessor: (Map map) => map['name'] as String,
                                ),
                                'value': Variable(
                                  accessor: (Map map) => map['value'] as num,
                                  scale: LinearScale(min: 0, marginMax: 0.1),
                                ),
                              },
                              marks: [
                                IntervalMark(
                                  label: LabelEncode(
                                      encoder: (tuple) => Label(
                                            tuple['name'].toString(),
                                          )),
                                  shape: ShapeEncode(
                                      value: RectShape(
                                    borderRadius: const BorderRadius.all(
                                        Radius.circular(10)),
                                  )),
                                  color: ColorEncode(
                                      variable: 'name',
                                      values: Defaults.colors10),
                                  elevation: ElevationEncode(value: 5),
                                )
                              ],
                              coord: PolarCoord(startRadius: 0.15),
                            ),
                          ),
                        )
                            .animate(delay: 400.ms)
                            .fade(duration: 400.ms)
                            .moveY(begin: 0.05, curve: Curves.easeOut),
                      ],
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
