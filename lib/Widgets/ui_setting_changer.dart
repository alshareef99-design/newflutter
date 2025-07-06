import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../Models/app_colors.dart';
import '../Providers/ui_provider.dart';

class UiSettingChanger extends StatefulWidget {
  const UiSettingChanger({super.key});

  @override
  State<UiSettingChanger> createState() => _UiSettingChangerState();
}

class _UiSettingChangerState extends State<UiSettingChanger> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    bool isAR = uiProvider.isAr;
    bool isDark = uiProvider.isDarkMode;

    return FutureBuilder<SharedPreferences>(
      future: SharedPreferences.getInstance(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const CircularProgressIndicator();
        }

        final prefs = snapshot.data!;
        prefs.setString("language", isAR ? "ar" : "en");
        return const Directionality(
          textDirection: TextDirection.ltr,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // SizedBox(
              //   width: 35,
              //   height: 50,
              //   child: GestureDetector(
              //     onTap: () async {
              //       final SharedPreferences prefs =
              //           await SharedPreferences.getInstance();
              //       await prefs.setString("language", isAR ? "en" : "ar");
              //       uiProvider.changeLanguage(
              //           isAR ? const Locale("en") : const Locale("ar"));
              //     },
              //     child: isAR
              //         ? Image.asset('icons/flags/png100px/us.png',
              //             package: 'country_icons')
              //         : Image.asset('icons/flags/png100px/sa.png',
              //             package: 'country_icons'),
              //   ),
              // ),
              // Switch(
              //   value: isDark,
              //   activeColor: customColors.primaryBG,
              //   activeTrackColor: customColors.primaryBG,
              //   thumbIcon: WidgetStateProperty.resolveWith<Icon?>(
              //       (Set<WidgetState> states) {
              //     return Icon(
              //       isDark
              //           ? PhosphorIcons.sun_fill
              //           : PhosphorIcons.moon_stars_fill,
              //       color: customColors.primaryText,
              //       size: 32,
              //     );
              //   }),
              //   hoverColor: customColors.primaryBG,
              //   trackOutlineColor: WidgetStateProperty.resolveWith<Color?>(
              //       (Set<WidgetState> states) {
              //     return customColors.primaryBG;
              //   }),
              //   inactiveThumbColor: customColors.primaryBG,
              //   inactiveTrackColor: customColors.primaryBG,
              //   onChanged: (value) {
              //     uiProvider
              //         .setThemeMode(value ? ThemeMode.dark : ThemeMode.light);
              //   },
              // )
            ],
          ),
        );
      },
    );
  }
}
