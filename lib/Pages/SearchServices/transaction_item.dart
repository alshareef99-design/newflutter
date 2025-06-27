import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/requests.dart';
import 'package:lsc/Providers/app_localizations.dart';

class TransactionItem extends StatelessWidget {
  final Requests request;
  final VoidCallback onTap;

  const TransactionItem({
    super.key,
    required this.request,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final localizations = AppLocalizations.of(context)!;

    final Color statusColor =
        _getStatusColor(request.status ?? 'Unknown', customColors);
    final DateTime creationDateTime = request.creation != null
        ? DateTime.parse(request.creation!)
        : DateTime.now();
    final String creationDate =
        DateFormat('yyyy-MM-dd').format(creationDateTime);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: Theme.of(context).brightness == Brightness.light
                  ? [customColors.secondaryBG, customColors.tertiaryBG]
                  : [
                      customColors.primaryText.withOpacity(.9),
                      customColors.primaryText.withOpacity(.7)
                    ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: customColors.tertiaryText.withOpacity(.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        request.title ?? localizations.translate("no_title"),
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 18,
                          color:
                              Theme.of(context).brightness == Brightness.light
                                  ? customColors.primaryText
                                  : customColors.tertiaryBG,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: statusColor,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        request.status ?? 'Unknown',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  '${localizations.translate("request_id")}: ${request.name}',
                  style: TextStyle(
                    fontSize: 14,
                    color: customColors.secondaryText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${localizations.translate("created_on")}: $creationDate',
                  style: TextStyle(
                    fontSize: 14,
                    color: customColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status, AppColors colors) {
    switch (status) {
      case 'New':
        return colors.secondary;
      case 'In Progress':
        return colors.warning;
      case 'Done':
        return colors.success;
      case 'Cancelled':
        return colors.danger;
      case 'On Hold':
        return Colors.grey;
      default:
        return Colors.blueGrey;
    }
  }
}
