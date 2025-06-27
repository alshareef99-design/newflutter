import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/requests.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'package:lsc/Widgets/default_button.dart';
import 'package:lsc/Widgets/file_upload.dart';
import 'package:lsc/Widgets/text_area_without_icon.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:provider/provider.dart';

import '../../Providers/app_localizations.dart';

class NewCommentForm extends StatefulWidget {
  final Requests item;

  const NewCommentForm({super.key, required this.item});

  @override
  State<NewCommentForm> createState() => _NewCommentFormState();
}

class _NewCommentFormState extends State<NewCommentForm> {
  TextEditingController commentTextController = TextEditingController();
  PlatformFile? file;

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;
    return Directionality(
      textDirection: uiProvider.isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              localizations.translate("addCommentDialogTitle"),
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 16,
                color: customColors.primaryText,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              widget.item.name ?? '',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: customColors.primaryText,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(
              height: 15,
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  FileUpload(
                    text: localizations.translate('file'),
                    onAdd: (choosedFile) {
                      setState(() {
                        file = choosedFile;
                      });
                    },
                    isRequired: false,
                    isMultiple: false,
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  TextAreaWithoutIcon(
                    text: localizations.translate('commentText'),
                    controller: commentTextController,
                    onTextChange: (value) {},
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            DefaultButton(
              text: localizations.translate("addNewComment"),
              onTap: () async {
                try {
                  await ServicesApis.createComment(
                    widget.item.name.toString(),
                    commentTextController.text,
                    file: file,
                  );
                  Navigator.of(context).pop(true);
                } catch (e) {
                  Navigator.of(context).pop(e);
                }
              },
              paddingBottom: 0,
              btnColor: customColors.secondary,
              btnSHColor: customColors.secondaryH,
            ),
            const SizedBox(
              height: 10,
            ),
            DefaultButton(
              text: localizations.translate("cancel"),
              paddingBottom: 0,
              onTap: () {
                Navigator.of(context).pop(false);
              },
              btnColor: customColors.primary,
              btnSHColor: customColors.primarySh,
            ),
          ],
        ),
      ),
    );
  }
}
