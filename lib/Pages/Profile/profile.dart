import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:lsc/Authentication/login_form.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Pages/PowerOfAttorney/power_of_attorney.dart';
import 'package:lsc/Pages/Profile/family_data_page.dart';
import 'package:lsc/Pages/Profile/user_documents_page.dart';
import 'package:lsc/Pages/Profile/view_user_data.dart';
import 'package:lsc/Pages/Referral/referral_page.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Tunnels/auth.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/custom_alert_dialog.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:provider/provider.dart';

import '../../Providers/ui_provider.dart';

class Profile extends StatefulWidget {
  final AdvancedDrawerController controller;
  const Profile({super.key, required this.controller});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  Map<String, dynamic>? _userData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final data = await OtherApis.getMyData();
      setState(() {
        _userData = data;
      });
    } catch (e) {
      // Handle error appropriately
      print("Failed to fetch user data: $e");
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    final localizations = AppLocalizations.of(context)!;

    Widget bodyContent;
    if (_isLoading) {
      bodyContent = const Center(child: CircularProgressIndicator());
    } else if (_userData == null) {
      bodyContent = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(localizations.translate('failed_to_load_data')),
            const SizedBox(height: 10),
            DefaultButton(
              text: localizations.translate('retry'),
              onTap: _fetchUserData,
              btnColor: customColors.primary,
              btnSHColor: customColors.primarySh,
            ),
          ],
        ),
      );
    } else {
      bodyContent = _buildBody(localizations, context, customColors);
    }

    return Scaffold(
      backgroundColor: customColors.primaryH,
      body: Column(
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
                          child: Icon(
                            value.visible ? Icons.clear : Icons.menu,
                            key: ValueKey<bool>(value.visible),
                            color: Colors.white,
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
                child: bodyContent,
              ),
            ),
          )
        ],
      ),
    );
  }

  SingleChildScrollView _buildBody(AppLocalizations localizations,
      BuildContext context, AppColors customColors) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            const SizedBox(
              height: 40,
            ),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(localizations.translate('personal_information')),
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => ViewUserData(
                              callBackValue: _userData!,
                              onUpdate: _fetchUserData,
                            )));
              },
            ),
            ListTile(
              leading: const Icon(Icons.people_outline),
              title: Text(localizations.translate('family_data')),
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const FamilyDataPage()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: Text(localizations.translate('power_of_attorney')),
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => PowerOfAttorneyPage(
                              controller: widget.controller,
                            )));
              },
            ),
            ListTile(
              leading: const Icon(Icons.folder_open_outlined),
              title: Text(localizations.translate('user_documents')),
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const UserDocumentsPage()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.card_giftcard_outlined),
              title: Text(localizations.translate('referral_program')),
              onTap: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const ReferralPage()));
              },
            ),
            const SizedBox(
              height: 20,
            ),
            DefaultButton(
              onTap: () {
                _showDisableAccountDialog(context, customColors, localizations);
              },
              text: localizations.translate('disable-account'),
              btnColor: customColors.danger,
              btnSHColor: customColors.danger.withOpacity(0.5),
            ),
            const SizedBox(
              height: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _showDisableAccountDialog(BuildContext context, AppColors customColors,
      AppLocalizations localizations) {
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return CustomAlertDialog(
          title: localizations.translate('are_you_sure'),
          description: localizations.translate('disable_account_confirmation'),
          backColor: customColors.tertiaryBG,
          textColor: customColors.primaryText,
          confirmText: localizations.translate('yes_disable_it'),
          submitColor: customColors.danger,
          onConfirm: () async {
            try {
              await Authorization.disableUser();
              // Log out and navigate to login screen
              Provider.of<PermissionsProvider>(context, listen: false).logout();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const LoginForm()),
                (Route<dynamic> route) => false,
              );
            } catch (e) {
              Navigator.pop(dialogContext); // Close the dialog
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content:
                      Text('${localizations.translate("globalError")}: $e'),
                  backgroundColor: customColors.danger,
                ),
              );
            }
          },
        );
      },
    );
  }
}
