import 'package:flutter/material.dart';

import '../Models/app_colors.dart';

AppColors get lightTheme => const AppColors(
  danger: LightMode.danger,
  warning: LightMode.warning,
  success: LightMode.success,
  successSh: LightMode.successSh,
  primary: LightMode.primary,
  primarySh: LightMode.primarySh,
  secondary: LightMode.secondary,
  secondarySh: LightMode.secondarySh,
  primaryBG: LightMode.primaryBG,
  primaryH: LightMode.primaryH,
  secondaryH: LightMode.secondaryH,
  secondaryBG: LightMode.secondaryBG,
  tertiaryBG: LightMode.tertiaryBG,
  primaryText: LightMode.primaryText,
  secondaryText: LightMode.secondaryText,
  tertiaryText: LightMode.tertiaryText,
  onPrimary: LightMode.onPrimary,
  hintPrimary: OldLightMode.hintPrimary,
    backgroundF: LightMode.backgroundF
);

 AppColors get darkTheme => const AppColors(
  danger: DarkMode.danger,
  warning: DarkMode.warning,
  success: DarkMode.success,
  successSh: DarkMode.successSh,
  primary: DarkMode.primary,
  primarySh: DarkMode.primarySh,
  secondary: DarkMode.secondary,
  secondarySh: DarkMode.secondarySh,
  primaryBG: DarkMode.primaryBG,
  secondaryBG: DarkMode.secondaryBG,
  primaryH: DarkMode.primaryH,
  secondaryH: DarkMode.secondaryH,
  tertiaryBG: DarkMode.tertiaryBG,
  primaryText: DarkMode.primaryText,
  secondaryText: DarkMode.secondaryText,
  tertiaryText: DarkMode.tertiaryText,
  onPrimary: DarkMode.onPrimary,
  hintPrimary: OldLightMode.hintPrimary,backgroundF: LightMode.backgroundF
);

const Color LogosColor = Color.fromRGBO(92, 123, 185, 1);

class OldLightMode {
  static const Color danger = Color(0xFFD32F2F);
  static const Color warning = Color(0xFFFFA000);
  static const Color success = Color(0xFF388E3C);
  static const Color successSh = Color(0x1A388E3C);

  static const Color primary = Color(0xFF991C20);
  static const Color primarySh = Color(0x1A991C20);
  static const Color secondary = Color(0xFF5978BB);
  static const Color secondarySh = Color(0x285A78BB);
  static const Color info = Color(0xFF1976D2);
  static const Color infoSh = Color(0x1A1976D2);
  static const Color hintPrimary = Color(0xffD3D8E5);

  static const Color primaryBG = Color(0xFFFFFFFF);
  static const Color newprimaryBG = Color(0xFFDCE6F6);
  static const Color secondaryBG = Color(0xFFF5F5F5);
  static const Color tertiaryBG = Color(0xFFFFFFFF);
  static const Color navBar = Color(0xCCFFFFFF);
  static const Color tabBar = Color(0xCCF7F7F7);

  static const Color primaryH = Color(0xFFF5F5F5);
  static const Color secondaryH = Color(0xFFF5F5F5);

  static const Color primaryText = Color(0xFF333333);
  static const Color secondaryText = Color(0xFF666666);
  static const Color tertiaryText = Color(0xFF999999);
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color onSecondary = Color(0xFFFFFFFF);

  static const Color border = Color(0xFFE0E0E0);
  static const Color divider = Color(0xFFF0F0F0);

  static const Color icon = Color(0xFFFFFFFF);
  static const Color activeIcon = Color(0xFF991C20);
  static const Color backgroudIcon = Color(0xFFF5E9E9);

  static const Color tabHeaderColor = Color(0xFF5978BB);
  static const Color tabRowsColor = Color(0xFFF5F5F5);
  static const Color tabFooterColor = Color(0xFFE0E0E0);
  static const Color itemBackgroundG1 = Color(0xFF5977BB);
  static const Color itemBackgroundG2= Color(0xFFA7B4FF);

  static  Color itemBackgroundG1Opac = Color.lerp(itemBackgroundG1, Colors.white, 0.9)!;
  static  Color itemBackgroundG2Opac= Color.lerp(itemBackgroundG2, Colors.white, 0.9)!;
}

class DarkMode {
  static const Color danger = Color(0xFFF44336);
  static const Color warning = Color(0xFFFFC107);

  static const Color success = Color(0xFF4CAF50);
  static const Color successSh = Color(0x1A4CAF50);

  static const Color primary = Color(0xFFC7282D);
  static const Color primarySh = Color(0x1AC7282D);
  static const Color secondary = Color(0xFF6F8FD8);
  static const Color secondarySh = Color(0x1A6F8FD8);

  static const Color primaryBG = Color(0xFF121212);
  static const Color secondaryBG = Color(0xFF353535);
  static const Color tertiaryBG = Color(0xFF2A2A2A);

  static const Color primaryH = Color(0xFF121212);
  static const Color secondaryH = Color(0xFF1E1E1E);

  static const Color primaryText = Color(0xFFE0E0E0);
  static const Color secondaryText = Color(0xFFA0A0A0);
  static const Color tertiaryText = Color(0xFF707070);
  static const Color onPrimary = Color(0xFFFFFFFF);

  static const Color icon = Color(0xFFFFFFFF);
  static const Color activeIcon = Color(0xFFC7282D);
}

class LightMode {
  // Alerts (unchanged)
  static const Color danger = Color(0xFFF44336);
  static const Color warning = Color(0xFFEB9500);

  // Success (slightly adjusted for light mode)
  static const Color success = Color(0xFF388E3C);
  static const Color successSh = Color(0x1A388E3C);
  static const Color backgroundF = Color(0xFFF9FAFB);

  // Primary & Secondary (unchanged, but shades adjusted)
  static const Color primary = Color(0xFFC7282D);
  static const Color primarySh = Color(0x1AC7282D);
  static const Color secondary = Color(0xFF5A78BB);
  static const Color secondarySh = Color(0x1A6F8FD8);

  // Backgrounds (Light theme)
  static const Color primaryBG = Color(0xFFDCE6F6); // Pure white
  // static const Color secondaryBG =
  //     Color(0xFFF5F5F5); // Light gray (e.g., for cards)
  // static const Color tertiaryBG =
  //     Color(0xFFE0E0E0); // Smoky white (darker than white)

  static const Color secondaryBG =
      Color.fromARGB(255, 235, 244, 255); // Light gray (e.g., for cards)
  static const Color tertiaryBG =
      Color.fromARGB(255, 204, 220, 254); // Smoky white (darker than white)

  // Highlights (lighter variants)
  static const Color primaryH = Color(0xFFFFFFFF); // White
  static const Color secondaryH = Color(0xFFFAFAFA); // Slightly off-white

  // Text (dark for light mode)
  static const Color primaryText = Color(0xFF212121); // Near-black
  static const Color secondaryText = Color(0xFF757575); // Medium gray
  static const Color tertiaryText = Color(0xFF9E9E9E); // Lighter gray
  static const Color onPrimary = Color(0xFF212121); // White (for text on primary color)

  // Icons
  static const Color icon =
      Color(0xFF424242); // Dark gray (visible on light BG)
  static const Color activeIcon = Color(0xFFC7282D); // Same as primary
}
