import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Models/service_category.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/ui_provider.dart';

class CategoryItem extends StatefulWidget {
  final bool isSelected;
  final ServiceCategory item;

  const CategoryItem({super.key, required this.isSelected, required this.item});

  @override
  State<CategoryItem> createState() => _CategoryItemState();
}

class _CategoryItemState extends State<CategoryItem> {
  IconData getIcon(String name) {
    switch (name) {
      case 'الاستشارات':
        return Icons.record_voice_over;
      case 'التقاضي':
        return Icons.gavel;
    }
    return Icons.menu;
  }

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final uiProvider = Provider.of<UiProvider>(context);
    return Card(
      elevation: 4,
      color: widget.isSelected
          ? !uiProvider.isDarkMode
              ? customColors.secondary.withOpacity(.8)
              : customColors.primaryText
          : customColors.secondaryBG,
      child: Container(
        width: 260,
        padding: const EdgeInsets.all(15),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Row(
            children: [
              Icon(
                getIcon(
                  widget.item.name,
                ),
                color: widget.isSelected
                    ? customColors.secondaryBG
                    : customColors.primaryText,
              ),
              const SizedBox(
                width: 15,
              ),
              Expanded(
                child: SizedBox(
                  child: Text(
                    widget.item.name,
                    overflow: TextOverflow.fade,
                    style: TextStyle(
                      color: widget.isSelected
                          ? customColors.secondaryBG
                          : customColors.primaryText,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
