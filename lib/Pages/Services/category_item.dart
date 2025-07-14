import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Models/service_category.dart';
import 'package:provider/provider.dart';

import '../../Helper/utilities.dart';
import '../../Models/app_colors.dart';
import '../../Providers/ui_provider.dart';

class CategoryItem extends StatefulWidget {
  final bool isSelected;
  final String title;
  final bool disabled;
  final VoidCallback onTap;
  final ServiceCategory? category; // Add optional category parameter

  const CategoryItem({
    super.key,
    required this.isSelected,
    required this.title,
    required this.onTap,
    this.disabled = false,
    this.category, // Add this parameter
  });

  @override
  State<CategoryItem> createState() => _CategoryItemState();
}

class _CategoryItemState extends State<CategoryItem> {
  IconData getIcon(String name) {
    // Handle both Arabic and English category names
    switch (name) {
      case 'الاستشارات':
      case 'Consultations':
        return Icons.record_voice_over;
      case 'التقاضي':
      case 'Litigation':
        return Icons.gavel;
      case 'أخرى':
      case 'Other':
        return PhosphorIcons.dots_three_outline;
      // Add more cases here for other top-level categories if they have specific icons
    }
    return PhosphorIcons.file_text_fill; // A generic default icon
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final uiProvider = Provider.of<UiProvider>(context);

    // Define colors based on state
    final Color cardColor = widget.disabled
        ? Colors.grey.withOpacity(0.5)
        : widget.isSelected
            ? customColors.secondary.withOpacity(0.8)
            : customColors.secondaryBG;

    final Color contentColor = widget.disabled
        ? Colors.white.withOpacity(0.7)
        : widget.isSelected
            ? customColors.secondaryBG
            : customColors.primaryText;

    return GestureDetector(
      onTap: widget.disabled ? null : widget.onTap,
      child: Opacity(
        opacity: widget.disabled ? 0.6 : 1.0,
        child: Card(
          elevation: widget.disabled ? 1 : 4,
          color: cardColor,
          child: Container(
            width: 260,
            padding: const EdgeInsets.all(15),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Icon(
                  getIcon(widget.title),
                  color: contentColor,
                  size: 40,
                ),
                const SizedBox(
                  height: 15,
                ),
                Expanded(
                  child: Text(
                    widget.category != null
                        ? translateCategoryName(context, widget.category!)
                        : translateCategoryNameString(context, widget.title),
                    textAlign: TextAlign.center,
                    overflow: TextOverflow.fade,
                    style: TextStyle(
                      color: contentColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
