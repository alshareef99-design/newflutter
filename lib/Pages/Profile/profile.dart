import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Models/requests.dart';
import 'package:lsc/Pages/Dashboard/services_tabs.dart';
import 'package:lsc/Pages/Dashboard/statics_container.dart';
import 'package:lsc/Pages/Profile/view_user_data.dart';
import 'package:lsc/Pages/Profile/family_section.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'package:lsc/Widgets/text_field_view_only.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/noti_provider.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';

class Profile extends StatefulWidget {
  final AdvancedDrawerController controller;

  const Profile({super.key, required this.controller});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  Map<String, dynamic> userData = {};
  bool _isLoading = true;
  bool _hasError = false;

  getUserProfile() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final data = await OtherApis.getMyData();
      if (!mounted) return;
      setState(() {
        userData = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getUserProfile();
  }

  @override
  Widget build(BuildContext context) {
    // Map<String, String> userData = {
    //   "fullName": "val",
    //   "englishName": "val",
    //   "gender": "val",
    //   "nationality": "v",
    //   "iqamaNumber": "va",
    //   "issuePlace": "va",
    //   "issueDateG": "va",
    //   "expiryDateG": "av",
    //   "issueDateH": "va",
    //   "expiryDateH": "va",
    //   "birthDateG": "c",
    //   "birthDateH": "c",
    //   "phone": "c",
    //   "email": "c",
    //   "address": "c",
    //   "postalCode": "c",
    // };

    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
        Provider.of<NotificationProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    const double cardMarginBottom = 10;
    print("userData : $userData");
    return Scaffold(
      backgroundColor: customColors.primaryH,
      body: Container(
        decoration: BoxDecoration(
          color: !uiProvider.isDarkMode
              ? customColors.secondary
              : customColors.tertiaryBG,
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
                        localizations.translate('profile'),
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
                  color: customColors.primaryH,
                  shape: RoundedRectangleBorder(
                    side: BorderSide(
                      width: 0.50,
                      color: customColors.primaryH,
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
                  child: SingleChildScrollView(
                    child: _isLoading
                        ? Center(
                            child: CircularProgressIndicator(
                              color: customColors.primaryText,
                            ),
                          )
                        : _hasError
                            ? Center(
                                child: Text(
                                  localizations.translate('errorLoadingData'),
                                  style: TextStyle(
                                    fontFamily: uiProvider.fontFamily,
                                    color: customColors.primaryText,
                                  ),
                                ),
                              )
                            : Column(
                                children: [
                                  ViewUserData(callBackValue: userData),
                                  const SizedBox(height: 20),
                                  const FamilySection(),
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
