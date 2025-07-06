import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:lsc/Helper/utilities.dart';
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
      padding: const EdgeInsets.symmetric(horizontal: 0.0, vertical: 8.0),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: getCardGradient(context),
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

                // Display customCategoryPath if available
                if (request.customCategoryPath != null &&
                    request.customCategoryPath!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: customColors.secondary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: customColors.secondary.withOpacity(0.3) ??
                            Colors.grey,
                        width: 0.5,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.folder_outlined,
                              size: 14,
                              color: customColors.secondary,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              localizations.translate("category_path"),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: customColors.secondary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        _buildCategoryPathWidget(
                          request.customCategoryPath!,
                          customColors,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryPathWidget(String path, AppColors colors) {
    final List<String> pathSegments = path.split('/');

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: pathSegments.asMap().entries.map((entry) {
        final int index = entry.key;
        final String segment = entry.value;
        final bool isLast = index == pathSegments.length - 1;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: isLast ? colors.secondary : colors.tertiaryBG,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                segment,
                style: TextStyle(
                  fontSize: 11,
                  color: isLast ? Colors.white : colors.primaryText,
                  fontWeight: isLast ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
            if (!isLast)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Icon(
                  Icons.chevron_right,
                  size: 12,
                  color: colors.secondaryText,
                ),
              ),
          ],
        );
      }).toList(),
    );
  }

  Color _getStatusColor(String status, AppColors colors) {
    // Keep status colors consistent with the status tabs
    const Map<String, Color> statusColors = {
      'New': Colors.blue,
      'جديد': Colors.blue,
      'In Progress': Colors.amber,
      'قيد التنفيذ': Colors.amber,
      'قيد_التنفيذ': Colors.amber,
      'Done': Colors.green,
      'تمت': Colors.green,
      'منتهي': Colors.green,
      'مكتمل': Colors.green,
      'Cancelled': Colors.red,
      'ملغي': Colors.red,
      'ملغى': Colors.red,
      'On Hold': Colors.grey,
      'قيد الانتظار': Colors.grey,
      'معلق': Colors.grey,
    };

    return statusColors[status] ?? Colors.blueGrey;
  }
}
