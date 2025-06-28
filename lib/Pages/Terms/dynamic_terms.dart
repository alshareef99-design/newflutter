import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/terms_data.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:provider/provider.dart';

class DynamicTermsPage extends StatefulWidget {
  final AdvancedDrawerController controller;
  final String termName;
  final String titleKey; // key for localization title to show in app bar

  const DynamicTermsPage(
      {super.key,
      required this.controller,
      required this.termName,
      required this.titleKey});

  @override
  State<DynamicTermsPage> createState() => _DynamicTermsPageState();
}

class _DynamicTermsPageState extends State<DynamicTermsPage> {
  bool isLoading = true;
  TermsData? data;

  @override
  void initState() {
    super.initState();
    _fetchData();
  }

  Future<void> _fetchData() async {
    try {
      final res = await OtherApis.getTerms(widget.termName);
      setState(() {
        data = res;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final customColors = Theme.of(context).extension<AppColors>()!;
    final localizations = AppLocalizations.of(context)!;
    bool isAR = uiProvider.isAr;

    if (isLoading) {
      return Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: customColors.primaryText),
        ),
      );
    }

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: !uiProvider.isDarkMode
              ? customColors.secondary
              : customColors.tertiaryBG,
        ),
        child: Column(
          children: [
            Directionality(
              textDirection: isAR ? TextDirection.ltr : TextDirection.rtl,
              child: Container(
                padding: const EdgeInsets.only(
                    left: 15, right: 15, top: 50, bottom: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => widget.controller.showDrawer(),
                      icon: ValueListenableBuilder<AdvancedDrawerValue>(
                        valueListenable: widget.controller,
                        builder: (_, value, __) {
                          return AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: Icon(
                              value.visible ? Icons.clear : Icons.menu,
                              key: ValueKey<bool>(value.visible),
                              color: Colors.white,
                            ),
                          );
                        },
                      ),
                    ),
                    Text(
                      localizations.translate(widget.titleKey),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontFamily: 'santo',
                        fontWeight: FontWeight.w600,
                      ),
                    )
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: customColors.primaryH,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Html(
                    data: data?.termText ?? '',
                    style: {
                      "body": Style(
                        color: customColors.primaryText,
                        fontSize: FontSize(14),
                      ),
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
