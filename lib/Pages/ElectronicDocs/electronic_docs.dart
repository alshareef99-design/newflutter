import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/user_document.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:provider/provider.dart';

class ElectronicDocsPage extends StatefulWidget {
  final AdvancedDrawerController controller;
  const ElectronicDocsPage({super.key, required this.controller});

  @override
  State<ElectronicDocsPage> createState() => _ElectronicDocsPageState();
}

class _ElectronicDocsPageState extends State<ElectronicDocsPage> {
  bool loading = true;
  List<UserDocument> docs = [];
  UserDocumentContent? currentContent;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final d = await OtherApis.getUserDocuments();
    setState(() {
      docs = d;
      loading = false;
    });
  }

  Future<void> _openDoc(UserDocument doc) async {
    setState(() {
      loading = true;
    });
    final content = await OtherApis.getUserDocumentContent(doc.name);
    setState(() {
      currentContent = content;
      loading = false;
    });
    if (mounted) {
      final colors = Theme.of(context).extension<AppColors>()!;
      showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: colors.secondaryBG,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20), topRight: Radius.circular(20)),
          ),
          builder: (ctx) {
            return Padding(
              padding:
                  EdgeInsets.only(bottom: MediaQuery.of(ctx).padding.bottom),
              child: SingleChildScrollView(
                child: Html(data: currentContent?.content ?? ''),
              ),
            );
          });
    }
  }

  String _formatDate(DateTime d) {
    return '${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final colors = Theme.of(context).extension<AppColors>()!;
    final loc = AppLocalizations.of(context)!;
    final isAR = uiProvider.isAr;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: !uiProvider.isDarkMode ? colors.secondary : colors.tertiaryBG,
        ),
        child: Column(children: [
          Directionality(
            textDirection: isAR ? TextDirection.ltr : TextDirection.rtl,
            child: Container(
              padding: const EdgeInsets.only(
                  left: 15, right: 15, top: 50, bottom: 15),
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                        icon: const Icon(Icons.menu, color: Colors.white),
                        onPressed: () => widget.controller.showDrawer()),
                    Text(loc.translate('electronic-files'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'santo')),
                  ]),
            ),
          ),
          Expanded(
            child: Container(
              padding: const EdgeInsets.only(bottom: 5, right: 16, left: 16),
              decoration: ShapeDecoration(
                color: colors.primaryH,
                shape: const RoundedRectangleBorder(
                  side: BorderSide(width: 0.5, color: Color(0xFF344054)),
                  borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(15),
                      topRight: Radius.circular(15)),
                ),
              ),
              child: loading
                  ? Center(
                      child:
                          CircularProgressIndicator(color: colors.primaryText))
                  : docs.isEmpty
                      ? Center(child: Text(loc.translate('noData')))
                      : ListView.builder(
                          itemCount: docs.length,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          itemBuilder: (c, i) {
                            final d = docs[i];
                            return InkWell(
                              onTap: () => _openDoc(d),
                              child: Container(
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  gradient: getCardGradient(context),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                          Text(d.title ?? d.name,
                                              style: TextStyle(
                                                  color: colors.primaryText,
                                                  fontWeight: FontWeight.w600)),
                                          const SizedBox(height: 4),
                                          Text(
                                              d.creation != null
                                                  ? _formatDate(
                                                      DateTime.tryParse(
                                                              d.creation!) ??
                                                          DateTime.now())
                                                  : '',
                                              style: TextStyle(
                                                  color: colors.secondaryText,
                                                  fontSize: 12)),
                                        ])),
                                    const Icon(Icons.download_outlined)
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
            ),
          )
        ]),
      ),
    );
  }
}
