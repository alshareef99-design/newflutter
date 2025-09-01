import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:intl/intl.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/requests.dart';
import 'package:lsc/Pages/Services/service_details_page.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Widgets/icon_view.dart';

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
            color: Colors.white,
            //  gradient: getCardGradient(context),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: customColors.tertiaryText.withOpacity(.2),
                blurRadius: 10,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          padding: const EdgeInsets.all(18.0).copyWith(bottom: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              IntrinsicHeight(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      width: 6,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          color: customColors.primary),
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Expanded(
                      flex: 10,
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
                    Expanded(
                      flex: 5,
                      child: Container(
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          request.status ?? 'Unknown',
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 18,
                            height: 1,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Divider(
                color: customColors.primaryBG,
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child:
                            buildViewData(Icons.person_outlined, request.name)),
                  ),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: buildViewData(
                          Icons.calendar_month_outlined, creationDate,
                          color: customColors.primary),
                    ),
                  ),
                  TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                ServiceDetailsPage(request: request),
                          ),
                        );
                      },
                      child: Text(localizations.translate("viewDetails"),
                          style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: customColors.secondary)))
                ],
              ),

              /*   const SizedBox(height: 4),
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
              ],*/
            ],
          ),
        ),
      ),
    );
  }

  Widget buildViewData(icon, title, {Color? color}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconView(
          icon: icon,
          color: color,
        ),
        const SizedBox(
          width: 5,
        ),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              title,
              style: TextStyle(
                fontSize: 14,
                // color: customColors.secondaryText,
              ),
            ),
          ),
        ),
      ],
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
