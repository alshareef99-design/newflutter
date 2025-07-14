import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:provider/provider.dart';

import '../Models/app_colors.dart';
import '../Providers/app_localizations.dart';
import '../Providers/ui_provider.dart';

class ViewFile extends StatefulWidget {
  final PlatformFile target;
  final String? text;

  const ViewFile({super.key, required this.target, this.text});

  @override
  State<ViewFile> createState() => _ViewFileState();
}

class _ViewFileState extends State<ViewFile> {
  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    return Column(
      children: [
        if (widget.text != null) ...[
          Text(
            widget.text!,
            style: TextStyle(
              color: customColors.primaryText,
              fontSize: 10,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(
            height: 5,
          ),
        ],
        widget.target.extension! == "jpg"
            ? Image.file(
                File(widget.target.path!),
                width: 300,
                height: 120,
                fit: BoxFit.cover,
              )
            : Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Icon(
                      widget.target.extension! == "doc"
                          ? PhosphorIcons.file_doc
                          : PhosphorIcons.file_pdf,
                      color: customColors.primaryText,
                      size: 50,
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: Text(
                        widget.target.name,
                        style: TextStyle(
                          fontFamily: uiProvider.fontFamily,
                          color: customColors.primaryText,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                  ],
                ),
              ),
      ],
    );
  }
}
