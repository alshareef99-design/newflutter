import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:intl/intl.dart' as formats;
import 'package:lsc/Models/requests.dart';
import 'package:lsc/Pages/Services/service_details_page.dart';
import 'package:lsc/Widgets/icon_label.dart';
import 'package:lsc/Widgets/status_item.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/ui_provider.dart';

class ServiceItem extends StatefulWidget {
  final Requests item;
  final Function() onSuccess;

  const ServiceItem({
    super.key,
    required this.item,
    required this.onSuccess,
  });

  @override
  State<ServiceItem> createState() => _ServiceItemState();
}

class _ServiceItemState extends State<ServiceItem> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return Directionality(
      textDirection: uiProvider.isAr ? TextDirection.rtl : TextDirection.ltr,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width * .6,
                child: Text(
                  widget.item.title ?? '',
                  style: TextStyle(
                    color: customColors.primaryText,
                    fontSize: 18,
                    overflow: TextOverflow.ellipsis,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              StatusItem(state: widget.item.status!),
            ],
          ),
          Container(
            constraints: const BoxConstraints(maxHeight: 100),
            child: SingleChildScrollView(
              child: Text(
                widget.item.description ?? localizations.translate("noDesc"),
                style: TextStyle(
                  color: customColors.primaryText,
                  fontSize: 14,
                  fontWeight: FontWeight.w300,
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 25,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconLabel(
                text: widget.item.name ?? '',
                icon: PhosphorIcons.user_circle_fill,
                onTap: () {},
                color: !uiProvider.isDarkMode
                    ? customColors.primaryText
                    : const Color.fromRGBO(205, 230, 244, 1),
              ),
              const SizedBox(
                width: 15,
              ),
              IconLabel(
                text: formats.DateFormat(
                        'dd-MMM-yyyy', uiProvider.isAr ? 'ar' : 'en')
                    .format(DateTime.parse(widget.item.creation!)),
                icon: PhosphorIcons.calendar,
                onTap: () {},
                color: !uiProvider.isDarkMode
                    ? customColors.primaryText
                    : const Color.fromRGBO(205, 230, 244, 1),
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconLabel(
                text: localizations.translate("showMore"),
                textSize: 18,
                icon: PhosphorIcons.circles_three_fill,
                iconSize: 20,
                color: !uiProvider.isDarkMode
                    ? customColors.secondary
                    : const Color.fromRGBO(205, 230, 244, 1),
                onTap: () async {
                  final result = await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ServiceDetailsPage(request: widget.item),
                    ),
                  );
                  if (result == true) {
                    widget.onSuccess();
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}
