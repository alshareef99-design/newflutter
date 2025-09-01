import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/noti.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:intl/intl.dart' as formats;
import 'package:lsc/Providers/noti_provider.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
import 'package:lsc/Widgets/icon_label.dart';
import 'package:provider/provider.dart';
import 'package:lsc/Helper/utilities.dart';

class NotificationItem extends StatefulWidget {
  final Noti item;

  const NotificationItem({super.key, required this.item});

  @override
  State<NotificationItem> createState() => _NotificationItemState();
}

class _NotificationItemState extends State<NotificationItem> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
        Provider.of<NotificationProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    // Define different gradients based on notification type
    LinearGradient getNotificationGradient() {
      return getCardGradient(context);
    }

    // Define text color based on notification type
    Color getTextColor() {
      return customColors.primaryText;
    }

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: OldLightMode.itemBackgroundG1Opac,
       // gradient: getNotificationGradient(),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: customColors.tertiaryText.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Read indicator
          if (!widget.item.isRead)
            Positioned(
              top: 12,
              right: uiProvider.isAr ? null : 12,
              left: uiProvider.isAr ? 12 : null,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: customColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(15),
            child: Opacity(
              opacity: widget.item.isRead ? 0.7 : 1.0,
              child: SizedBox(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Directionality(
                      textDirection: uiProvider.isAr
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            widget.item.documentName,
                            style: TextStyle(
                              color: getTextColor(),
                              fontFamily: uiProvider.fontFamily,
                              fontSize: 20,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            widget.item.documentType,
                            style: TextStyle(
                              color: getTextColor().withOpacity(.7),
                              fontFamily: uiProvider.fontFamily,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    Text(
                      widget.item.subject,
                      style: TextStyle(
                        color: getTextColor(),
                        fontFamily: uiProvider.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(
                      height: 12,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconLabel(
                          text: formats.DateFormat(
                                  'dd-MMM-yyyy', uiProvider.isAr ? 'ar' : 'en')
                              .format(DateTime.parse(widget.item.creation)),
                          icon: PhosphorIcons.calendar,
                          onTap: () {},
                          color: getTextColor(),
                        ),
                        const SizedBox(
                          width: 15,
                        ),
                        IconLabel(
                          text: widget.item.owner,
                          icon: PhosphorIcons.user_circle_fill,
                          onTap: () {},
                          color: getTextColor(),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
