import 'package:flutter/animation.dart';
import 'package:flutter/material.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

hexStringToColor(String hexColor) {
  hexColor = hexColor.toUpperCase().replaceAll("#", "");
  if (hexColor.length == 6) {
    hexColor = "FF$hexColor";
  }
  return Color(int.parse(hexColor, radix: 16));
}

String urlProvider() {
  return "https://takamol.lsc-sa.net/api/method/";
}

String urlFileProvider() {
  return "https://takamol.lsc-sa.net/api/method";
}

Uri urlHttpProvider(root) {
  return Uri.https("takamol.lsc-sa.net", "/api/method$root");
}

Uri urlHttpProviderQuery(root, {Map<String, dynamic>? queryParams}) {
  return Uri.https("takamol.lsc-sa.net", "/api/method$root", queryParams);
}

Future<void> viewFile(fileName) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  String token = prefs.getString("token") ?? "";
  Uri uri = Uri.parse(
      "${urlHttpProvider("/lsc_api.lsc_api.attach_file.download_file")}?authorization=Bearer $token&file=$fileName");
  print(uri.toString());
  await launchUrl(
    uri,
    webViewConfiguration: WebViewConfiguration(
      headers: {"authorization": "Bearer $token"},
    ),
    mode: LaunchMode.externalApplication,
  );
}

LinearGradient getCardGradient(BuildContext context) {
  final customColors = Theme.of(context).extension<AppColors>()!;
  final uiProvider = Provider.of<UiProvider>(context);
  return LinearGradient(
    colors: !uiProvider.isDarkMode
        ? [customColors.secondaryBG, customColors.tertiaryBG]
        : [
            customColors.secondaryBG.withOpacity(.25),
            customColors.secondaryBG.withOpacity(.15)
          ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
