import 'package:flutter/material.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/request_comment.dart';
import 'package:intl/intl.dart' as formats;
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:flutter_html/flutter_html.dart';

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
  void initState() {
    super.initState();
    // Initialize locales for timeago
    timeago.setLocaleMessages('ar', timeago.ArMessages());
    timeago.setLocaleMessages('en', timeago.EnMessages());
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    final isAttachment = widget.comment.commentType == "Attachment";
    final DateTime commentDate = DateTime.parse(widget.comment.creation);
    final String timeAgoText = timeago.format(
      commentDate,
      locale: uiProvider.isAr ? 'ar' : 'en',
    );

    return Container(
      margin: EdgeInsets.symmetric(vertical: 5,horizontal: 15),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(colors: [
          OldLightMode.itemBackgroundG1.withOpacity(0.1),
          OldLightMode.itemBackgroundG2.withOpacity(0.1)
        ])
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: Color(0xffF6D393),
            radius: 25,
            child: Text(
              (widget.comment.commentBy?.isNotEmpty == true 
                ? widget.comment.commentBy![0] 
                : (widget.comment.owner?.isNotEmpty == true ? widget.comment.owner![0] : '?')),
              style: TextStyle(fontSize: 30),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [

                          SizedBox(width: 5,),
                          Flexible(
                            child: Text(
                              widget.comment.commentBy ?? widget.comment.owner ?? "",
                              style: TextStyle(
                                fontFamily: uiProvider.fontFamily,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                color: customColors.primaryText,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 14,
                          color: customColors.secondaryText.withOpacity(0.7),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          timeAgoText,
                          style: TextStyle(
                            color: customColors.primaryText.withOpacity(.6),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ],
                ),
                /*Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            Icon(
                              Icons.access_time_rounded,
                              size: 14,
                              color: customColors.secondaryText.withOpacity(0.7),
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                timeAgoText,
                                style: TextStyle(
                                  color: customColors.primaryText.withOpacity(.6),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [

                            const SizedBox(width: 4),
                            _buildCommentTypeBadge(isAttachment, customColors),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),*/

                const SizedBox(height: 6),

                // Comment content bubble
                Align(
                  alignment:
                      uiProvider.isAr ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.9,
                    ),
                    margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 10),
                    padding: const EdgeInsets.all(16),
                 /*   decoration: BoxDecoration(
                      color: uiProvider.isDarkMode
                          ? customColors.primaryText.withOpacity(0.9)
                          : customColors.tertiaryBG,
                      borderRadius: BorderRadius.circular(16).copyWith(
                        bottomLeft: uiProvider.isAr
                            ? const Radius.circular(16)
                            : const Radius.circular(4),
                        bottomRight: uiProvider.isAr
                            ? const Radius.circular(4)
                            : const Radius.circular(16),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.08),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),*/
                    child: isAttachment
                        ? _buildAttachmentContent()
                        : _buildHtmlCommentContent(uiProvider, customColors),
                  ),
                ),

              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentTypeBadge(bool isAttachment, AppColors customColors) {
    Color bgColor;
    Color textColor;
    IconData? icon;

    switch (widget.comment.commentType) {
      case "Attachment":
        bgColor = customColors.secondary.withOpacity(0.2);
        textColor = customColors.secondary;
        icon = Icons.attach_file;
        break;
      case "Assignment":
        bgColor = Colors.purple.withOpacity(0.2);
        textColor = Colors.purple;
        icon = Icons.assignment_ind;
        break;
      case "Unshared":
        bgColor = Colors.red.withOpacity(0.2);
        textColor = Colors.red;
        icon = Icons.remove_circle_outline;
        break;
      default:
        bgColor = customColors.primary.withOpacity(0.15);
        textColor = customColors.primary;
        icon = Icons.comment;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          ...[
            Icon(
              icon,
              size: 12,
              color: textColor,
            ),
            const SizedBox(width: 3),
          ],
          Text(
            widget.comment.commentType ?? "",
            style: TextStyle(
              fontFamily: Provider.of<UiProvider>(context).fontFamily,
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAttachmentContent() {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;

    return InkWell(
      onTap: () {
        final RegExp regex = RegExp(r'href="([^"]*)"');
        final Match? match = regex.firstMatch(widget.comment.content!);
        if (match != null) {
          final String url = match.group(1)!; // e.g. /private/files/....jpg
          viewFile(url);
        }
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
        decoration: BoxDecoration(
          color: customColors.secondary.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: customColors.secondary.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.insert_drive_file,
              color: customColors.secondary,
              size: 22,
            ),
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                "Tap To Show File",
                style: TextStyle(
                  fontFamily: uiProvider.fontFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: customColors.secondary,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHtmlCommentContent(
      UiProvider uiProvider, AppColors customColors) {
    final String content = widget.comment.content ?? "";

    // If content seems to be plain text (no html tags) fall back to simple Text widget
    final bool looksLikeHtml = content.contains('<') && content.contains('>');

    if (!looksLikeHtml) {
      return Text(
        content,
        textWidthBasis: TextWidthBasis.parent,
        style: TextStyle(
          fontFamily: uiProvider.fontFamily,
          fontSize: 18,
          color: uiProvider.isDarkMode
              ? Colors.white.withOpacity(0.9)
              : customColors.primaryText.withOpacity(0.9),
        ),
      );
    }

    return Html(
      data: content,
      style: {
        "html": Style(margin: Margins.zero, padding: HtmlPaddings.zero,),
        "body": Style(
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
          fontFamily: uiProvider.fontFamily,
          fontSize: FontSize(18),
          color: uiProvider.isDarkMode
              ? Colors.white.withOpacity(0.9)
              : customColors.primaryText.withOpacity(0.9),
        ),
        "p": Style(margin: Margins.zero, padding: HtmlPaddings.zero),
        "div": Style(margin: Margins.zero, padding: HtmlPaddings.zero),
      },
      // Links inside comment text (if any) will be handled automatically by flutter_html
    );
  }
}
