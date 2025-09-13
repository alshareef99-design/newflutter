import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/requests.dart';
import 'package:lsc/Pages/AvailablePackages/available_packages.dart';
import 'package:lsc/Pages/Dashboard/services_tabs.dart';
import 'package:lsc/Pages/Dashboard/statics_container.dart';
import 'package:lsc/Pages/Services/insert_new_service2.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'package:lsc/Widgets/MyContainer.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/svg_view.dart';
import 'package:provider/provider.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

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
    _initTargets();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      showTutorial();
    });
  }

  void _initTargets() {
    targets.add(
      TargetFocus(
        identify: "ListView",
        keyTarget: listKey,
        contents: [
          TargetContent(
            align: ContentAlign.bottom,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(Icons.swipe_down, color: Colors.white, size: 40),
                SizedBox(height: 8),
                Text(
                  "pollToRefreshMessage".tr,
                  style: TextStyle(color: Colors.white, fontSize: 18),
                ),
              ],
            ),
          ),
        ],
        shape: ShapeLightFocus.RRect,
        radius: 10,
      ),
    );
  }

  void showTutorial() {
    TutorialCoachMark(
      targets: targets,
      colorShadow: Colors.black87,
      textSkip: "skip".tr,
      opacityShadow: 0.8,
      onFinish: () => print("انتهى التلميح"),
    ).show(context: context);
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
      appBar: AppBar(
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Image.asset(
            'assets/Images/logo_mini.png',
            height: 30,
            width: 30,
          ),
        ),
        centerTitle: true,
        title: Text(
          key: listKey,
          '${localizations.translate('dashWelcome')},${userProvider.currentUser!.fullName!}',
          textAlign: TextAlign.right,
          style: const TextStyle(
            color: Colors.black,
            fontSize: 18,
            //
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [],
      ),
      body: Container(
        decoration: BoxDecoration(
          /*  color: !uiProvider.isDarkMode
              ? customColors.secondary
              : customColors.tertiaryBG,*/
          gradient: LinearGradient(
            colors: !uiProvider.isDarkMode
                ? [
                    OldLightMode.newprimaryBG,
                    OldLightMode.newprimaryBG,
                    customColors.primaryH,
                    // customColors.primaryH
                  ]
                : [customColors.primaryH, customColors.secondaryBG],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            /*      Directionality(
              textDirection: uiProvider.isAr ? TextDirection.ltr : TextDirection.rtl,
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

                  ],
                ),
              ),
            ),*/
            Expanded(
              child: RefreshIndicator(
                onRefresh: _handleRefresh,
                color: customColors.secondary,
                child: userProvider.isSubscribed
                    ? BuildContent()
                    : SingleChildScrollView(
                        child: BuildContent(),
                      ),
              ),
            )
          ],
        ),
      ),
    );
  }

  BuildContent() {
    return Column(
      children: [
        if (!userL.isSubscribed) ...[
          /*    const SizedBox(height: 16),
          Container(
            clipBehavior: Clip.hardEdge,
            margin: EdgeInsets.symmetric(horizontal: 15),
            width: double.infinity,
            decoration: BoxDecoration(
                image: DecorationImage(
                    image: AssetImage(
                      'assets/Images/background_home.png',
                    ),
                    fit: BoxFit.fill)),
            child: Stack(
              children: [
                Align(
                  child: Transform(
                      transform: Matrix4.translationValues(10, 10, 0),
                      child: Image.asset(
                        'assets/Images/logo_home.png',
                      )),
                  alignment: AlignmentDirectional.centerEnd,
                ),
                Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    spacing: 20,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'easyProfessionalLegalServicesAndSafe'.tr,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold),
                      ),
                      MyContainer(
                        onTap: () {
                          To(AvailablePackages());
                        },
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: Colors.white),
                        padding:
                            EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'tryNow'.tr,
                              style: TextStyle(
                                  color: customColors.secondary,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 18),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: customColors.secondary,
                              size: 14,
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                )
              ],
            ),
          ),*/
          const SizedBox(height: 16),
          Container(
            padding: EdgeInsets.all(15),
            clipBehavior: Clip.hardEdge,
            margin: EdgeInsets.symmetric(horizontal: 15),
            width: double.infinity,
            decoration: BoxDecoration(
                color: OldLightMode.itemBackgroundG1Opac,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: customColors.hintPrimary)),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.asset('assets/Images/image_home_2.png'),
                SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: Column(
                    spacing: 10,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'requestToConsult'.tr,
                        style: TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'requestToConsultMessage'.tr,
                        style: TextStyle(fontSize: 14),
                      ),
                      MyContainer(
                        onTap: () {
                          To(AvailablePackages());
                        },
                        decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: customColors.secondary),
                        padding:
                            EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'consultNow'.tr,
                              style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.white,
                              size: 14,
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: StaticsContainer(),
        ),
        if (userL.isSubscribed)
          Expanded(
            child: buildList(),
          )
        else
          buildList(),
      ],
    );
  }
  List<TargetFocus> targets = [];
  GlobalKey listKey = GlobalKey();
  buildList() {
    return ListView(

      physics: userL.isSubscribed
          ? AlwaysScrollableScrollPhysics()
          : NeverScrollableScrollPhysics(),
      shrinkWrap: true,
      padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      children: [
        Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(vertical: 20, horizontal: 15),
              decoration: BoxDecoration(
                //gradient: getCardGradient(context),
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: customColors.tertiaryText.withOpacity(.25),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("startByRequestingYourLegalService".tr,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      )),
                  const SizedBox(
                    height: 15,
                  ),
                  GridView.count(
                    crossAxisCount: 3,
                    crossAxisSpacing: 0,
                    mainAxisSpacing: 0,
                    childAspectRatio: 0.90,
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    children: [
                      _buildServiceCard(
                        icon: 'ContractConsultation', //ContractConsultation.svg
                        title: 'contractConsulting'.tr,
                        onTap: () {
                          To(const InsertNewService());
                        },
                      ),
                      _buildServiceCard(
                        icon: 'FilingLawsuits', //LitigationServices.svg
                        title: 'fieldServices'.tr,
                        onTap: () {
                          To(const InsertNewService());
                        },
                      ),
                      _buildServiceCard(
                        icon: 'LegalConsultation',
                        title: 'legalConsultations'.tr, //LegalConsultation.svg
                        onTap: () {
                          To(const InsertNewService());
                        },
                      ),
                     /* _buildServiceCard(
                        icon: 'AppointmentBooking',
                        title: 'datesReservation'.tr, //AppointmentBooking.svg
                        onTap: () {
                          To(const InsertNewService());
                        },
                      ),
                      _buildServiceCard(
                        icon: 'AppealandCassation',
                        title: 'appealAndCassation'.tr, //AppealandCassation.svg
                        onTap: () {
                          To(const InsertNewService());
                        },
                      ),
                      _buildServiceCard(
                        icon: 'FilingLawsuits',
                        title: 'fileTheSuits'.tr, //FilingLawsuits.svg
                        onTap: () {
                          To(const InsertNewService());
                        },
                      ),*/
                    ],
                  ),
                ],
              ),
            ),
            if (!userL.isSubscribed) ...[
              SizedBox(height: 10),
              Container(
                margin: EdgeInsets.only(top: 5, bottom: 0),
                padding: EdgeInsets.all(16).copyWith(top: 0),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade200),
                  boxShadow: [
                    BoxShadow(
                      color: customColors.tertiaryText.withOpacity(.25),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            "discoverSuitablePackage".tr,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.clip,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            To(const AvailablePackages());
                          },
                          child: Text(
                            "viewAll".tr,
                            style: TextStyle(
                              color: customColors.secondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Container(
                      decoration: BoxDecoration(
                          //  border: Border.all(color: Colors.grey.shade200),
                          // borderRadius: BorderRadius.circular(16),
                          ),
                      child: Column(
                        children: [
                          Padding(
                            padding: EdgeInsets.all(10),
                            child: Row(
                              children: [
                                Image.asset(
                                  "assets/Images/unsubscribe_icon.png",
                                  width: 50,
                                  height: 50,
                                ),
                                SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        "dashMessage".tr,
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        overflow: TextOverflow.clip,
                                      ),
                                      SizedBox(height: 6),
                                      Text(
                                        "launchPrice".tr,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: const Color(0xFF981D20),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Divider(
                            color: customColors.primaryBG,
                          ),
                          SizedBox(height: 10),
                          InkWell(
                            onTap: () {
                              To(const AvailablePackages());
                            },
                            child: Container(
                              width: double.infinity,
                              padding: EdgeInsets.symmetric(vertical: 14),
                              decoration: BoxDecoration(
                                color: customColors.secondary,
                                borderRadius:
                                    BorderRadius.all(Radius.circular(16)),
                                //  Radius.circular(16),
                                // bottomLeft: Radius.circular(16),
                                // bottomRight: Radius.circular(16),
                              ),
                              child: Center(
                                child: Text(
                                  "discoverPackages".tr,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
            ServicesTabs(
              key: _servicesTabsKey,
              withSearch: false,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildServiceCard({
    required String icon,
    required String title,
    required VoidCallback onTap,
  }) {
    final lineHeight = (14) * (1.2);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Expanded(
          child: MyContainer(
            onTap: onTap,
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
                color: const Color(0xFFF8E6E6), // Light pink background
                shape: BoxShape.circle),
            child: Center(
              child: SvgView(
                icon,
                size: 50,
                color: const Color(0xFF8B4513), // Brown icon color
              ),
            ),
          ),
        ),
        const SizedBox(height: 5),
        SizedBox(
          height: lineHeight * 2.2,
          child: Text(
            title,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.clip,
            style: const TextStyle(
              fontSize: 14,
              height: 1.2,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
