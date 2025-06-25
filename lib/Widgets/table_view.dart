import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../Helper/utilities.dart';
import '../Models/app_colors.dart';
import '../Providers/app_localizations.dart';
import '../Providers/noti_provider.dart';
import '../Providers/ui_provider.dart';
import '../Providers/user_provider.dart';

class TableView extends StatefulWidget {
  final Map<dynamic, dynamic> dataTable;
  final String title;
  final Color bgColor;
  final Color txtColor;

  TableView({
    super.key,
    required this.dataTable,
    required this.title,
    required this.bgColor,
    required this.txtColor,
  });

  @override
  State<TableView> createState() => _TableViewState();
}

class _TableViewState extends State<TableView> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
        Provider.of<NotificationProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    Container getTabItem(title, context) {
      return Container(
        color: widget.bgColor,
        width: MediaQuery.of(context).size.width * .30,
        padding: const EdgeInsets.all(8),
        child: Text(
          "$title : ",
          textDirection: TextDirection.rtl,
          style: TextStyle(
            color: widget.txtColor,
            fontFamily: uiProvider.fontFamily,
          ),
        ),
      );
    }

    Widget getTabData(data, context) {
      return Expanded(
        child: Container(
          color: widget.bgColor,
          padding: const EdgeInsets.all(8),
          child: Text(
            data,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: widget.txtColor,
              overflow: TextOverflow.ellipsis,
              fontFamily: uiProvider.fontFamily,
            ),
          ),
        ),
      );
    }

    Widget _buildKeyValueRow(String label, String value, context) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          getTabItem(label, context),
          getTabData(value, context),
        ],
      );
    }

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          width: MediaQuery.of(context).size.width * .95,
          decoration: ShapeDecoration(
            shape: RoundedRectangleBorder(
              side: BorderSide(
                width: 0.50,
                color: widget.bgColor,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(8),
                topRight: Radius.circular(8),
              ),
            ),
            color: widget.bgColor,
          ),
          child: SizedBox(
            width: MediaQuery.of(context).size.width * .95,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  widget.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: widget.txtColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    fontFamily: uiProvider.fontFamily,
                  ),
                ),
                Divider(
                  color: widget.txtColor,
                ),
                ...widget.dataTable.entries
                    .map((entry) =>
                        _buildKeyValueRow(entry.key, entry.value, context))
                    .toList(),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
