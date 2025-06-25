import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:provider/provider.dart';

import '../Models/app_colors.dart';

class StatusItem extends StatefulWidget {
  final String state;

  const StatusItem({super.key, required this.state});

  @override
  State<StatusItem> createState() => _StatusItemState();
}

class _StatusItemState extends State<StatusItem> {

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    return Container(
      decoration: ShapeDecoration(
        color: !uiProvider.isDarkMode
            ? customColors.secondary.withOpacity(.8)
            :   const Color.fromRGBO(205, 230, 244, 1),
        shape: RoundedRectangleBorder(
          side: const BorderSide(
            width: 0.50,
            color: Color(0xFFD0D5DD),
          ),
          borderRadius: BorderRadius.circular(
            10,
          ),
        ),
      ),
      padding: const EdgeInsets.all(5),
      child: Text(
        widget.state,
        textAlign: TextAlign.right,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 14,
          fontFamily: 'santo',
          fontWeight: FontWeight.w600,
          letterSpacing: 0.50,
        ),
      ),
    );
  }
}
