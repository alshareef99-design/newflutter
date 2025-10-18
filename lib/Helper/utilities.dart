import 'package:flutter/animation.dart';
import 'package:flutter/material.dart';
import 'package:lsc/Constants/api_config.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/NavigationService.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/service_category.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Providers/user_provider.dart';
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
  return ApiConfig.apiBaseUrl;
}

String urlFileProvider() {
  return ApiConfig.apiBaseUrlNoSlash;
}

Uri urlHttpProvider(root) {
  return ApiConfig.buildUri(root);
}

Uri urlHttpProviderQuery(root, {Map<String, dynamic>? queryParams}) {
  return ApiConfig.buildUri(root, queryParams);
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
    // Use the backend domain (not portal) for token_to_cookies_redirector
    final Uri uri = ApiConfig.buildUri(
      ApiConfig.tokenToCookiesRedirectorPath,
      {
        'token': token,
        'target_url': fileName,
        'is_mobile': '1', // Indicate this is from mobile/app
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
        ? [OldLightMode.itemBackgroundG1Opac, OldLightMode.itemBackgroundG2Opac]
        : [
            customColors.secondaryBG.withOpacity(.25),
            customColors.secondaryBG.withOpacity(.15)
          ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}

/// Translates category names based on the current app language
String translateCategoryName(BuildContext context, ServiceCategory category) {
  final uiProvider = Provider.of<UiProvider>(context, listen: false);
  final localizations = AppLocalizations.of(context);

  // If localizations is not available, fall back to the appropriate field
  if (localizations == null || uiProvider.isAr) {
    return category.catName;
  }

  // Use the appropriate field based on language
  final categoryName = category.catName;

  // Handle special cases for common category names
  if (categoryName == "أخرى" ||
      categoryName == "اخرى" ||
      categoryName == "Other" ||
      categoryName == "اَخرى") {
    return localizations.translate("other");
  } else if (categoryName == "الاستشارات") {
    return localizations.translate("consultations");
  } else if (categoryName == "التقاضي") {
    return localizations.translate("litigation");
  } else if (categoryName == "الخدمات الإدارية") {
    return localizations.translate("administrative_services");
  }

  // For other categories, return the appropriate language version
  return categoryName;
}

/// Translates a category name string based on the current app language
String translateCategoryNameString(BuildContext context, String categoryName) {
  final uiProvider = Provider.of<UiProvider>(context, listen: false);
  final localizations = AppLocalizations.of(context);

  // If localizations is not available, return the original string
  if (localizations == null) {
    return categoryName;
  }

  // Handle special cases for common category names
  if (categoryName == "أخرى") {
    return localizations.translate("other");
  } else if (categoryName == "الاستشارات") {
    return localizations.translate("consultations");
  } else if (categoryName == "التقاضي") {
    return localizations.translate("litigation");
  } else if (categoryName == "الخدمات الإدارية") {
    return localizations.translate("administrative_services");
  }

  // For other categories, return the original string
  return categoryName;
}
Future To( Widget widget)  {
  return  Navigator.of(kContext).push(MaterialPageRoute(builder: (BuildContext context) => widget));
}
Future toRemoveAll( Widget widget) async {
  Navigator.pushAndRemoveUntil(NavigationService.navigatorKey.currentContext!, MaterialPageRoute(builder: (context) => widget), (_) => false);
  //return await Navigator.of(context).push(MaterialPageRoute(builder: (BuildContext context) => widget));
}
AppColors get customColors => Theme.of(kContext).extension<AppColors>()!;
UiProvider get uiProvider => Provider.of<UiProvider>(kContext,listen: false);
UiProvider get uiProviderL => Provider.of<UiProvider>(kContext,);
PermissionsProvider get user => Provider.of<PermissionsProvider>(kContext, listen: false);
PermissionsProvider get userL => Provider.of<PermissionsProvider>(kContext,);


extension Trans on String?{
  String get tr {
    final ctx = kContextSafe;
    if (ctx == null) return this ?? '';
    return AppLocalizations.of(ctx)?.translate(this??'') ?? this ?? '';
  }
}
