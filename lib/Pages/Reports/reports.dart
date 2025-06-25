import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:graphic/graphic.dart';
import 'package:lsc/Pages/Dashboard/statics_container.dart';
import 'package:provider/provider.dart';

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
      {
        'value': legalServicesHrs,
        'name': localizations.translate('dashLegalServices')
      },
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
      {
        'genre': localizations.translate('dashLegalServices'),
        'sold': legalServicesHrs
      },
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
                  child: CustomScrollView(
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Column(
                          children: [
                            const StaticsContainer(),const SizedBox(height: 10,),
                            SizedBox(
                              height: 200,
                              child: Chart(
                                data: basicData,
                                variables: {
                                  'genre': Variable(
                                    accessor: (Map map) =>
                                        map['genre'] as String,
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
                            ),const SizedBox(height: 10,),
                            SizedBox(
                              height: 300,
                              child: Chart(
                                data: roseData,
                                variables: {
                                  'name': Variable(
                                    accessor: (Map map) =>
                                        map['name'] as String,
                                  ),
                                  'value': Variable(
                                    accessor: (Map map) => map['value'] as num,
                                    scale: LinearScale(min: 0, marginMax: 0.1),
                                  ),
                                },
                                marks: [
                                  IntervalMark(
                                    label: LabelEncode(
                                        encoder: (tuple) =>
                                            Label(tuple['name'].toString())),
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
                          ],
                        ),
                      )
                    ],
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
