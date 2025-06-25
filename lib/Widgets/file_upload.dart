import 'dart:io';

import 'package:dotted_border/dotted_border.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:lsc/Widgets/view_file.dart';
import 'package:provider/provider.dart';

import '../Models/app_colors.dart';
import '../Providers/app_localizations.dart';
import '../Providers/ui_provider.dart';

class FileUpload extends StatefulWidget {
  final String text;
  final Function(PlatformFile file) onAdd;
  final bool isRequired;
  final bool isMultiple;

  const FileUpload({
    Key? key,
    required this.text,
    required this.onAdd,
    required this.isRequired,
    required this.isMultiple,
  }) : super(key: key);

  @override
  State<FileUpload> createState() => _FileUploadState();
}

class _FileUploadState extends State<FileUpload> {
  @override
  void initState() {
    super.initState();
  }

  PlatformFile? _imageFile;

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    Future<void> _pickImage() async {
      try {
        FilePickerResult? result = await FilePicker.platform.pickFiles(
          allowMultiple: widget.isMultiple,
          type: FileType.custom,
          allowedExtensions: ['jpg', 'pdf', 'doc'],
        );
        if (result == null) return;
        setState(() {
          _imageFile = result.files.first;
          widget.onAdd(result.files.first);
        });
      } on MissingPluginException catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("FilePicker not supported: ${e.message}")),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${e.toString()}")),
        );
      }
    }

    return GestureDetector(
      onTap: _pickImage,
      child: DottedBorder(
        color: customColors.primaryText,
        padding: const EdgeInsets.all(5),
        dashPattern: const [10, 5],
        radius: const Radius.circular(4),
        strokeWidth: .5,
        child: SizedBox(
          width: 148,
          height: 145,
          child: _imageFile != null
              ? ViewFile(target: _imageFile!, text: widget.text)
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.text,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: customColors.primaryText,
                        fontSize: 14,
                        fontFamily: uiProvider.fontFamily,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.10,
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Row(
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
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
