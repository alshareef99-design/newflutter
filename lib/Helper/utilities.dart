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

Future<void> viewFile(String fileName) async {
  final SharedPreferences prefs = await SharedPreferences.getInstance();

  // Attempt to read stored auth information
  final String? token = prefs.getString('token');
  final String? sid = prefs.getString('session_id');

  // 1. If the caller already supplied a full URL (http/https), open it directly.
  if (fileName.startsWith('http://') || fileName.startsWith('https://')) {
    await launchUrl(Uri.parse(fileName), mode: LaunchMode.externalApplication);
    return;
  }

  // 2. If a token exists and the passed value looks like a path (starts with '/'),
  //    build a redirector URL that will exchange the token for cookies and then
  //    navigate the browser to the private file.
  if (token != null && token.isNotEmpty && fileName.startsWith('/')) {
    final Uri uri = Uri.https(
      'portal.lsc-sa.net',
      '/api/method/lsc_api.lsc_api.plain_browser.token_to_cookies_redirector',
      {
        'token': token,
        'target_url': fileName,
      },
    );

    await launchUrl(uri, mode: LaunchMode.externalApplication);
    return;
  }

  // 3. Fallback – use the old download_file endpoint (works for invoice numbers
  //    or bare filenames). This keeps existing code paths functional.
  final Uri fallbackUri =
      urlHttpProvider('/lsc_api.lsc_api.attach_file.download_file')
          .replace(queryParameters: {
    'file': fileName.startsWith('/') ? fileName.substring(1) : fileName,
  });

  final headers = <String, String>{};
  if (sid != null && sid.isNotEmpty) {
    headers['Cookie'] = 'sid=$sid';
  } else if (token != null && token.isNotEmpty) {
    headers['authorization'] = 'Bearer $token';
  }

  await launchUrl(
    fallbackUri,
    webViewConfiguration: headers.isEmpty
        ? const WebViewConfiguration()
        : WebViewConfiguration(headers: headers),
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
