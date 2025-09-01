import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:fluentui_system_icons/fluentui_system_icons.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Widgets/MyContainer.dart';
import 'package:lsc/Widgets/svg_view.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:lsc/Widgets/view_file.dart';

import '../Models/app_colors.dart';
import '../Providers/app_localizations.dart';
import '../Providers/ui_provider.dart';

class FileUpload extends StatefulWidget {
  final String? text;
  final Function(PlatformFile file) onAdd;
  final bool isRequired;
  final bool isMultiple;

  const FileUpload({
    super.key,
    required this.text,
    required this.onAdd,
    required this.isRequired,
    required this.isMultiple,
  });

  @override
  State<FileUpload> createState() => _FileUploadState();
}

class _FileUploadState extends State<FileUpload> {
  @override
  void initState() {
    super.initState();
  }

  PlatformFile? _imageFile;

  final ImagePicker _imagePicker = ImagePicker();

  Future<void> _pickFromGallery() async {
    try {
      final XFile? picked =
          await _imagePicker.pickImage(source: ImageSource.gallery);
      if (picked == null) return;

      // Convert to PlatformFile so the rest of the app can treat it uniformly.
      final bytes = await picked.readAsBytes();
      final file = PlatformFile(
        name: p.basename(picked.path),
        path: picked.path,
        bytes: bytes,
        size: bytes.length,
      );

      setState(() {
        _imageFile = file;
        widget.onAdd(file);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gallery error: $e")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    Future<void> pickImage() async {
      // Offer user choice between gallery and file system
      showModalBottomSheet(
        context: context,
        builder: (ctx) => SafeArea(
          child: Wrap(
            children: [
              // ListTile(
              //   leading: const Icon(Icons.photo_library),
              //   title: Text(localizations.translate("Gallery")),
              //   onTap: () async {
              //     Navigator.of(ctx).pop();
              //     await _pickFromGallery();
              //   },
              // ),
              ListTile(
                leading: const Icon(Icons.folder_open),
                title: Text(localizations.translate("Files")),
                onTap: () async {
                  Navigator.of(ctx).pop();
                  try {
                    FilePickerResult? result =
                        await FilePicker.platform.pickFiles(
                      allowMultiple: widget.isMultiple,
                      type: FileType.custom,
                      allowedExtensions: [
                        'jpg',
                        'jpeg',
                        'png',
                        'heic',
                        'pdf',
                        'doc',
                        'docx',
                      ],
                    );
                    if (result == null) return;
                    setState(() {
                      _imageFile = result.files.first;
                      widget.onAdd(result.files.first);
                    });
                  } on MissingPluginException catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content:
                              Text("FilePicker not supported: ${e.message}")),
                    );
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("Error: ${e.toString()}")),
                    );
                  }
                },
              ),
              SizedBox(height: MediaQuery.of(context).padding.bottom)
            ],
          ),
        ),
      );
    }

    return MyContainer(
      onTap: pickImage,
      decoration: BoxDecoration(
        gradient: getCardGradient(context),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: customColors.hintPrimary)
      ),
      child: SizedBox(
        width: 148,
        height: 145,
        child: _imageFile != null
            ? ViewFile(target: _imageFile!, text: widget.text)
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgView('document-upload'),
                  if (widget.text != null) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        widget.text!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: customColors.primaryText,
                          fontSize: 14,
                          fontFamily: uiProvider.fontFamily,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.10,
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                  ],
               /*   Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      widget.isRequired
                          ? const Icon(
                              Icons.star,
                              color: Colors.red,
                              size: 10,
                            )
                          : const SizedBox(),
                      Text(
                        localizations.translate("documentupload"),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: customColors.primaryText.withOpacity(.6),
                          fontSize: 14,
                          fontFamily: uiProvider.fontFamily,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.10,
                        ),
                      ),
                    ],
                  ),*/
                ],
              ),
      ),
    );
  }
}
