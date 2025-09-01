import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lsc/Helper/NavigationService.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Widgets/MyContainer.dart';
import 'package:lsc/Widgets/flip_view.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String? title;
  final Widget? leading;
  final bool haveLeading;
  final List<Widget>? actions;
  final bool centerTitle;
  final PreferredSizeWidget? bottom;
  final bool isClose;
  final Color backgroundColor;
  final bool automaticallyImplyLeading;
  final bool isDark;
  final IconThemeData? iconTheme;
  final double? elevation;

  const CustomAppBar({
    super.key,
    this.title,
    this.leading,
    this.haveLeading = true,
    this.actions,
    this.centerTitle = true,
    this.isDark = false,
    this.bottom,
    this.isClose = false,
    this.backgroundColor = Colors.white,
    this.automaticallyImplyLeading = true,
    this.iconTheme,
    this.elevation,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      centerTitle: centerTitle,
      leading: leading ??
          (haveLeading
              ? (Navigator.canPop(context)
                  ? Center(
                      child: CustomBackButton(),
                    )
                  : null)
              : null),
      automaticallyImplyLeading: automaticallyImplyLeading,
      // backgroundColor: backgroundColor,
      clipBehavior: Clip.hardEdge,
      shadowColor: Colors.grey.shade500,
      systemOverlayStyle:
          isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      actions: actions,
      bottom: bottom,
      iconTheme: iconTheme,
      elevation: 0,
      scrolledUnderElevation: 5,
      title: title != null
          ? Text(
              title!,
              style: TextStyle(
                  color: iconTheme?.color ??
                      Theme.of(context).textTheme.bodySmall?.color,
                  fontWeight: FontWeight.w700),
            )
          : null,
    );
  }

  Widget buildCloseButton(bool isClose, Color iconColor) {
    return IconButton(
      icon: Icon(isClose ? Icons.close : Icons.arrow_back, color: iconColor),
      onPressed: () {
        Navigator.pop(kContext);
        // يمكنك تخصيص سلوك الزر هنا
        // print('${isClose ? 'closeButtonPressed'.t : 'backButtonPressed'.t}');
      },
    );
  }

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0.0));
}

class CustomBackButton extends StatelessWidget {
  const CustomBackButton({
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MyContainer(
      margin: EdgeInsets.all(7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: customColors.hintPrimary),
      ),
      onTap: () => Navigator.pop(context),
      child: Center(
        child: const Icon(
          Icons.arrow_back_ios,
          size: 20,
          color: Color(0xFF2C365A),
        ),
      ),
    );
  }
}
