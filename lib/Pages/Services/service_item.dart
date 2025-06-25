import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:intl/intl.dart' as formats;
import 'package:lsc/Models/requests.dart';
import 'package:lsc/Pages/Services/service_full_item.dart';
import 'package:lsc/Widgets/icon_label.dart';
import 'package:lsc/Widgets/status_item.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/noti_provider.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';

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
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
        Provider.of<NotificationProvider>(context, listen: false);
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
                  widget.item.customCategoryPath!,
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
                text: widget.item.name,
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
                  var a = await showModalBottomSheet(
                    context: context,
                    backgroundColor: customColors.secondaryBG,
                    elevation: 2,
                    isScrollControlled: true,
                    shape: const RoundedRectangleBorder(
                      side: BorderSide(
                        width: 0.50,
                        color: Color(0x14344054),
                      ),
                      borderRadius: BorderRadius.only(
                        topRight: Radius.circular(21),
                        topLeft: Radius.circular(21),
                      ),
                    ),
                    builder: (BuildContext context) {
                      return Container(
                        color: Colors.transparent,
                        height: MediaQuery.of(context).size.height * .95,
                        width: MediaQuery.of(context).size.width,
                        child: ServiceFullItem(item: widget.item),
                      );
                    },
                  );
                  if (a != null && a != false) {
                    widget.onSuccess();
                  } else {
                    print("no need to reload");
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
