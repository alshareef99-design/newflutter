import 'package:flutter/material.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/request_comment.dart';
import 'package:intl/intl.dart' as formats;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Models/app_colors.dart';
import '../../Providers/ui_provider.dart';

class CommentItem extends StatefulWidget {
  final RequestComment comment;

  const CommentItem({
    super.key,
    required this.comment,
  });

  @override
  State<CommentItem> createState() => _CommentItemState();
}

class _CommentItemState extends State<CommentItem> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    return Column(
      children: [
        const SizedBox(
          height: 12,
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Text(
              formats.DateFormat('dd-MMM-yyyy', uiProvider.isAr ? 'ar' : 'en')
                  .format(
                DateTime.parse(widget.comment.creation),
              ),
              style: TextStyle(
                color: customColors.primaryText.withOpacity(.5),
                fontSize: 12,
              ),
            ),
            Text(
              "${widget.comment.owner!} - ${widget.comment.commentType}",
              style: TextStyle(
                fontFamily: uiProvider.fontFamily,
                fontSize: 10,
                fontWeight: FontWeight.w300,
                color: customColors.primaryText.withOpacity(.5),
              ),
              softWrap: true,
            ),
          ],
        ),
        Align(
          alignment:
              uiProvider.isAr ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: MediaQuery.of(context).size.width,
            margin: const EdgeInsets.symmetric(
              vertical: 5,
              horizontal: 10,
            ),
            padding: const EdgeInsets.all(10),
            constraints: const BoxConstraints(
              minHeight: 50,
            ),
            decoration: BoxDecoration(
              color: uiProvider.isDarkMode
                  ? customColors.primaryText
                  : customColors.tertiaryBG,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(15),
                topRight: const Radius.circular(15),
                bottomLeft:
                    uiProvider.isAr ? const Radius.circular(15) : Radius.zero,
                bottomRight:
                    uiProvider.isAr ? Radius.zero : const Radius.circular(15),
              ),
              boxShadow: [
                BoxShadow(
                  color: customColors.secondaryBG,
                  blurRadius: 5,
                ),
              ],
            ),
            child: widget.comment.commentType == "Attachment"
                ? GestureDetector(
                    onTap: () {
                      final RegExp regex = RegExp(r'href="/private/files/([^"]*)"');
                      final Match? match =
                          regex.firstMatch(widget.comment.content!);
                      if (match != null) {
                        final String filePath = match.group(1)!;
                        viewFile(filePath);
                      }
                    },
                    child: Text(
                      "Tap To Show File",
                      style: TextStyle(fontFamily: uiProvider.fontFamily),
                    ),
                  )
                : Text(
                    widget.comment.content!,
                    style: TextStyle(fontFamily: uiProvider.fontFamily),
                    softWrap: true,
                  ),
          ),
        ),
      ],
    );
  }
}
