import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/file_upload.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/noti_provider.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';
import '../../Widgets/default_button.dart';
import '../../Widgets/text_field_without_icon.dart';

class InsertNewDocument extends StatefulWidget {
  const InsertNewDocument({super.key});

  @override
  State<InsertNewDocument> createState() => _InsertNewDocumentState();
}

class _InsertNewDocumentState extends State<InsertNewDocument> {
  PlatformFile? targetFile;
  final TextEditingController _documentTitleTextController =
      TextEditingController();

  @override
  void dispose() {
    _documentTitleTextController.dispose();
    super.dispose();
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
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Directionality(
            textDirection:
                uiProvider.isAr ? TextDirection.rtl : TextDirection.ltr,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  localizations.translate("addNewDocument"),
                  style: TextStyle(
                    color: customColors.primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(
                  child: GestureDetector(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Icon(
                      PhosphorIcons.x_bold,
                      color: customColors.primaryText,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(
          height: 20,
        ),
        Expanded(
            child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: TextFieldWithoutIcon(
                text: localizations.translate("documentName"),
                controller: _documentTitleTextController,
                onTextChange: (value) {
                  setState(() {});
                },
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            FileUpload(
              text: localizations.translate("document"),
              isRequired: true,
              isMultiple: false,
              onAdd: (file) {
                setState(() {
                  targetFile = file;
                });
              },
            ),
            const SizedBox(
              height: 10,
            ),
          ],
        )),
        const SizedBox(
          height: 10,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DefaultButton(
            text: localizations.translate("addRequest"),
            btnColor: customColors.secondary,
            btnSHColor: customColors.secondarySh,
            onTap: () async {
              try {
                await OtherApis.uploadDocuments(
                  targetFile!,
                  attachmentName: _documentTitleTextController.text,
                );
                Navigator.of(context).pop(true);
              } catch (e) {
                Navigator.of(context).pop(e);
              }
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: DefaultButton(
            text: localizations.translate("cancel"),
            onTap: () async {
              Navigator.of(context).pop(false);
            },
            btnColor: customColors.primary,
            btnSHColor: customColors.primarySh,
          ),
        ),
        SizedBox(
          height: MediaQuery.of(context).padding.bottom,
        ),
      ],
    );
  }
}
