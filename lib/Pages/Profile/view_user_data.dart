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
  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    Map<String, String> userData = {
      "fullName": (widget.callBackValue['full_name'] ??
              [
                widget.callBackValue['first_name'],
                widget.callBackValue['middle_name'],
                widget.callBackValue['last_name']
              ]
                  .where((part) => part != null && part.toString().isNotEmpty)
                  .join(' '))
          .toString(),
      "nationalId": widget.callBackValue['username'] ??
          widget.callBackValue['custom_id_number'] ??
          '',
      "englishName": [
        widget.callBackValue['englishFirstName'],
        widget.callBackValue['englishSecondName'],
        widget.callBackValue['englishThirdName'],
        widget.callBackValue['englishLastName']
      ].where((part) => part != null && part.toString().isNotEmpty).join(' '),
      "gender": localizations.translate(widget.callBackValue['gender'] ?? ''),
      "nationality": widget.callBackValue['custom_nationality'] ??
          widget.callBackValue['nationality'] ??
          '',
    };

    Map<String, String> idInfo = {
      // "iqamaNumber": widget.callBackValue['custom_id_number']?.toString() ??
      //     widget.callBackValue['iqamaNumber']?.toString() ??
      //     widget.callBackValue['PersonId']?.toString() ??
      //     '',
      "issuePlace": widget.callBackValue['iqamaIssuePlaceDesc'] ??
          widget.callBackValue['idIssuePlace'] ??
          '',
      "issueDateG": widget.callBackValue['iqamaIssueDateG'] ??
          widget.callBackValue['idIssueDateG'] ??
          '',
      "expiryDateG": widget.callBackValue['iqamaExpiryDateG'] ??
          widget.callBackValue['idExpiryDateG'] ??
          '',
      "issueDateH": widget.callBackValue['iqamaIssueDateH'] ??
          widget.callBackValue['idIssueDate'] ??
          '',
      "expiryDateH": widget.callBackValue['iqamaExpiryDateH'] ??
          widget.callBackValue['idExpiryDate'] ??
          '',
    };

    Map<String, String> birthInfo = {
      "birthDateG": widget.callBackValue['birth_date'] ??
          widget.callBackValue['dateOfBirthG'] ??
          '',
      "birthDateH": widget.callBackValue['dateOfBirthH'] ?? '',
    };

    Map<String, String> contactInfo = {
      "phone": widget.callBackValue['phone'] ??
          widget.callBackValue['mobile_no'] ??
          '',
      "email": widget.callBackValue['email'] ?? '',
      "address": widget.callBackValue['location'] ??
          widget.callBackValue['address'] ??
          '',
      "postalCode": widget.callBackValue['postalCode'] ?? '',
    };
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
            gradient: getCardGradient(context),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: customColors.tertiaryText.withOpacity(.25),
                blurRadius: 10,
                offset: const Offset(0, -3),
              ),
            ],
          ),
          child: Column(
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
                  child: TextFieldViewOnly(
                    text: localizations.translate(entry.key),
                    value: entry.value,
                  ),
                ),
              )
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        getSection("personalInfo", userData)
            .animate(delay: const Duration(milliseconds: 80))
            .fade(duration: 400.ms)
            .slideY(begin: 0.1, curve: Curves.easeOut),
        getSection("idInfo", idInfo)
            .animate(delay: const Duration(milliseconds: 160))
            .fade(duration: 400.ms)
            .slideY(begin: 0.1, curve: Curves.easeOut),
        getSection("birthInfo", birthInfo)
            .animate(delay: const Duration(milliseconds: 240))
            .fade(duration: 400.ms)
            .slideY(begin: 0.1, curve: Curves.easeOut),
        getSection("contactInfo", contactInfo)
            .animate(delay: const Duration(milliseconds: 240))
            .fade(duration: 400.ms)
            .slideY(begin: 0.1, curve: Curves.easeOut),
      ],
    );
  }
}
