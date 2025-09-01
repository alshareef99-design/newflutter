import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Widgets/text_field_view_only.dart';
import 'package:provider/provider.dart';

class ViewUserData extends StatefulWidget {
  final Map<String, dynamic> callBackValue;

  const ViewUserData({
    super.key,
    required this.callBackValue,
  });

  @override
  State<ViewUserData> createState() => _ViewUserDataState();
}

class _ViewUserDataState extends State<ViewUserData> {
  // Helper function to get the first available value from a list of keys
  String getFirstAvailableValue(List<String> keys) {
    for (var key in keys) {
      var value = widget.callBackValue[key];
      if (value != null &&
          value.toString().isNotEmpty &&
          value.toString() != '-') {
        return value.toString();
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    // Helper to remove empty fields
    Map<String, String> filterEmptyFields(Map<String, String> input) {
      return Map.fromEntries(
        input.entries.where((e) => e.value.trim().isNotEmpty),
      );
    }

    Map<String, String> userData = {
      "fullName": [
        getFirstAvailableValue(['first_name', 'firstName']),
        getFirstAvailableValue(['middle_name', 'secondName']),
        getFirstAvailableValue(['last_name', 'lastName'])
      ].where((part) => part.toString().isNotEmpty).join(' '),
      "nationalId": getFirstAvailableValue([
        'username',
        'custom_id_number',
        'iqamaNumber',
        'PersonId',
      ]),
      "englishName": getFirstAvailableValue([
        'fullname_en',
      ]) !=
          ''
          ? getFirstAvailableValue([
        'fullname_en',
        'englishFirstName',
        'englishSecondName',
        'englishThirdName',
        'englishLastName',
      ])
          : [
        getFirstAvailableValue(['englishFirstName']),
        getFirstAvailableValue(['englishSecondName']),
        getFirstAvailableValue(['englishThirdName']),
        getFirstAvailableValue(['englishLastName'])
      ].where((part) => part.toString().isNotEmpty).join(' '),
      "gender": localizations.translate(getFirstAvailableValue(['gender'])),
      "nationality": getFirstAvailableValue([
        'custom_nationality',
        'nationality',
        'nationalityDesc',
      ]),
    };
    userData = filterEmptyFields(userData);

    Map<String, String> idInfo = {
      // "iqamaNumber": getFirstAvailableValue([
      //   'custom_id_number', 'iqamaNumber', 'PersonId',
      // ]),
      "issuePlace": getFirstAvailableValue([
        'iqamaIssuePlaceDesc',
        'idIssuePlace',
        'iqamaIssuePlaceCode',
      ]),
      "issueDateG": getFirstAvailableValue([
        'iqamaIssueDateG',
        'idIssueDateG',
      ]),
      "expiryDateG": getFirstAvailableValue([
        'iqamaExpiryDateG',
        'idExpiryDateG',
      ]),
      "issueDateH": getFirstAvailableValue([
        'iqamaIssueDateH',
        'idIssueDate',
      ]),
      "expiryDateH": getFirstAvailableValue([
        'iqamaExpiryDateH',
        'idExpiryDate',
      ]),
    };
    idInfo = filterEmptyFields(idInfo);

    Map<String, String> birthInfo = {
      "birthDateG": getFirstAvailableValue([
        'birth_date',
        'dateOfBirthG',
      ]),
      "birthDateH": getFirstAvailableValue([
        'dateOfBirthH',
      ]),
    };
    birthInfo = filterEmptyFields(birthInfo);

    Map<String, String> contactInfo = {
      "phone": getFirstAvailableValue([
        'phone',
        'mobile_no',
      ]),
      "email": getFirstAvailableValue([
        'email',
      ]),
      "address": getFirstAvailableValue([
        'location',
        'address',
      ]),
      "postalCode": getFirstAvailableValue([
        'postalCode',
      ]),
    };
    contactInfo = filterEmptyFields(contactInfo);
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
    Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
    Provider.of<NotificationProvider>(context, listen: false);
    final customColors = Theme.of(context).extension<AppColors>()!;
    const double cardMarginBottom = 10;
    Widget getSection(String title, Map<String, String> items) {
      return Container(
        width: MediaQuery.of(context).size.width,
        padding: const EdgeInsets.all(16),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: customColors.tertiaryText.withOpacity(.25),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  height: 20,
                ),
                Text(
                  localizations.translate(title),
                  style: TextStyle(
                    color: customColors.primaryText,
                    fontFamily: uiProvider.fontFamily,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(
                  height: cardMarginBottom,
                ),
                ...items.entries.map(
                      (entry) => Container(
                    padding: const EdgeInsets.all(8),
                    margin: const EdgeInsets.only(bottom: cardMarginBottom),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(localizations.translate(entry.key),style: TextStyle(fontSize: 16,fontWeight: FontWeight.w700),),
                        SizedBox(height: 8,),
                        TextFieldViewOnly(
                         // text: localizations.translate(entry.key),
                          value: entry.value,
                        ),
                      ],
                    ),
                  ),
                )
              ],
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        if (userData.isNotEmpty)
          getSection("personalInfo", userData)
              .animate(delay: const Duration(milliseconds: 80))
              .fade(duration: 400.ms)
              .slideY(begin: 0.1, curve: Curves.easeOut),
        if (idInfo.isNotEmpty)
          getSection("idInfo", idInfo)
              .animate(delay: const Duration(milliseconds: 160))
              .fade(duration: 400.ms)
              .slideY(begin: 0.1, curve: Curves.easeOut),
        if (birthInfo.isNotEmpty)
          getSection("birthInfo", birthInfo)
              .animate(delay: const Duration(milliseconds: 240))
              .fade(duration: 400.ms)
              .slideY(begin: 0.1, curve: Curves.easeOut),
        if (contactInfo.isNotEmpty)
          getSection("contactInfo", contactInfo)
              .animate(delay: const Duration(milliseconds: 240))
              .fade(duration: 400.ms)
              .slideY(begin: 0.1, curve: Curves.easeOut),
      ],
    );
  }
}
