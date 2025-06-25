import 'package:flutter/material.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:provider/provider.dart';

import '../Providers/ui_provider.dart';

class IconLabel extends StatefulWidget {
  final String text;
  final double textSize;
  final IconData icon;
  final double iconSize;
  final Function onTap;

  final Color color;

  final Color shadow;

  const IconLabel({
    super.key,
    required this.text,
    this.textSize = 14,
    required this.icon,
    this.iconSize = 18,
    required this.onTap,
    this.color = const Color.fromRGBO(205, 230, 244, 1),
    this.shadow = const Color(0x4C068AC8),
  });

  @override
  State<IconLabel> createState() => _IconLabelState();
}

class _IconLabelState extends State<IconLabel> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    return Directionality(
      textDirection: uiProvider.isAr ? TextDirection.rtl : TextDirection.ltr,
      child: InkWell(
        highlightColor: Colors.grey[200],
        onTap: () => {widget.onTap()},
        child: Row(
          children: [
            Icon(
              widget.icon,
              size: widget.iconSize,
              color:
                  uiProvider.isDarkMode ? widget.color : customColors.secondary,
            ),
            const SizedBox(
              width: 5,
            ),
            Center(
              child: Text(
                widget.text,
                style: TextStyle(
                  color:
                  uiProvider.isDarkMode ? widget.color : customColors.secondary,
                  fontSize: widget.textSize,
                  fontFamily: 'santo',
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
