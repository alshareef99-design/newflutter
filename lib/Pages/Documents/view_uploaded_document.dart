import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:intl/intl.dart' as formats;
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/paid_invoices.dart';
import 'package:lsc/Models/uploaded_documents.dart';
import 'package:lsc/Widgets/icon_button.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/noti_provider.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';

class ViewUploadedDocument extends StatefulWidget {
  final UploadedDocuments document;

  const ViewUploadedDocument({super.key, required this.document});

  @override
  State<ViewUploadedDocument> createState() => _ViewUploadedDocumentState();
}

class _ViewUploadedDocumentState extends State<ViewUploadedDocument> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
        Provider.of<NotificationProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return Column(
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: !uiProvider.isDarkMode
                    ? [customColors.secondaryBG, customColors.tertiaryBG]
                    : [
                        customColors.primaryText.withOpacity(.9),
                        customColors.primaryText.withOpacity(.7)
                      ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: customColors.tertiaryText.withOpacity(.25),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: Container(
              width: 260,
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.document.name,
                        style: TextStyle(
                          color: !uiProvider.isDarkMode
                              ? customColors.onPrimary
                              : customColors.tertiaryBG,
                          fontFamily: uiProvider.fontFamily,
                          fontWeight: FontWeight.w600,
                          fontSize: 20,
                        ),
                      ),
                      const SizedBox(
                        height: 15,
                      ),
                      DefaultButtonWithIcon(
                        text: localizations.translate("printInvoice"),
                        textColor: !uiProvider.isDarkMode
                            ? Colors.white
                            : customColors.primaryText,
                        onTap: () {
                          RegExp regex = RegExp(r'([^/]+\.\w+)$');
                          Match? match =
                              regex.firstMatch(widget.document.pathUrl);
                          if (match != null) {
                            String fileName = match.group(0)!;
                            print(fileName);
                            viewFile(fileName);
                          } else {
                            print("No filename found");
                          }
                        },
                        btnColor: !uiProvider.isDarkMode
                            ? customColors.secondary
                            : customColors.tertiaryBG.withOpacity(.8),
                        btnSHColor: !uiProvider.isDarkMode
                            ? customColors.secondary.withOpacity(.8)
                            : customColors.tertiaryBG.withOpacity(.8),
                        icon: PhosphorIcons.printer,
                        margin: const EdgeInsets.all(0),
                      )
                    ],
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.document.size,
                        style: TextStyle(
                          color: !uiProvider.isDarkMode
                              ? customColors.onPrimary.withOpacity(.6)
                              : customColors.tertiaryBG.withOpacity(.6),
                          fontFamily: uiProvider.fontFamily,
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        formats.DateFormat(
                                'dd-MMM-yyyy', uiProvider.isAr ? 'ar' : 'en')
                            .format(DateTime.parse(
                                widget.document.date.toString())),
                        style: TextStyle(
                          color: !uiProvider.isDarkMode
                              ? customColors.onPrimary.withOpacity(.6)
                              : customColors.tertiaryBG.withOpacity(.6),
                          fontFamily: uiProvider.fontFamily,
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 15,
                  )
                ],
              ),
            ),
          ),
        ),
        const SizedBox(
          height: 20,
        ),
      ],
    );
  }
}
