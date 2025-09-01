import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/user_document.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/custom_app_bar.dart';
import 'package:lsc/Widgets/global_container.dart';
import 'package:lsc/Widgets/icon_button.dart';
import 'package:lsc/Widgets/icon_view.dart';
import 'package:provider/provider.dart';

import 'package:intl/intl.dart' as formats;

class ElectronicDocsPage extends StatefulWidget {
  final AdvancedDrawerController? controller;
  const ElectronicDocsPage({super.key,  this.controller});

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
      appBar: CustomAppBar(title: 'electronic-files'.tr,),
      body: GlobalContainer(

        child: loading
            ? Center(
                child:
                    CircularProgressIndicator(color: colors.primaryText))
            : docs.isEmpty
                ? Center(child: Text(loc.translate('noData')))
                : ListView.builder(
                    itemCount: docs.length,
                    padding: const EdgeInsets.symmetric(vertical: 16,horizontal: 15),
                    itemBuilder: (c, i) {
                      final d = docs[i];
                      return Column(
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: customColors.tertiaryText.withOpacity(.25),
                                    blurRadius: 10,
                                    offset: const Offset(0, -3),
                                  ),
                                ],
                              ),
                              child: Container(
                                width: 260,
                                padding: const EdgeInsets.all(15),
                                child: Column(
                                  children: [
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            Image.asset('assets/Images/document.png'),
                                            SizedBox(width: 10,),
                                            Text(
                                             d.title??'',
                                              style: TextStyle(
                                                color: !uiProvider.isDarkMode
                                                    ? customColors.onPrimary
                                                    : customColors.primaryText,
                                                fontFamily: uiProvider.fontFamily,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 20,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(
                                          height: 15,
                                        ),
                                        DefaultButtonWithIcon(
                                          text: "printInvoice".tr,
                                          textColor: !uiProvider.isDarkMode
                                              ? Colors.white
                                              : customColors.primaryText,
                                          onTap: () {
                                            _openDoc(d);

                                          },
                                          btnColor: !uiProvider.isDarkMode
                                              ? customColors.secondary
                                              : customColors.tertiaryBG.withOpacity(.8),
                                          btnSHColor: !uiProvider.isDarkMode
                                              ? customColors.secondary.withOpacity(.8)
                                              : customColors.tertiaryBG.withOpacity(.8),
                                          icon: PhosphorIcons.printer,
                                          margin: const EdgeInsets.all(0),
                                        )
                                      ],
                                    ),
                                    Divider(height: 15,color: OldLightMode.hintPrimary,),
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          children: [
                                            IconView(icon:Icons.calendar_month_outlined,color: customColors.primary,),
                                            const SizedBox(width: 5,),
                                            Text(
                                              formats.DateFormat(
                                                  'dd-MMM-yyyy', uiProvider.isAr ? 'ar' : 'en')
                                                  .format(
                                                  DateTime.parse(d.creation.toString())),
                                              style: TextStyle(
                                                color: !uiProvider.isDarkMode
                                                    ? customColors.secondaryText
                                                    : customColors.tertiaryBG.withOpacity(.8),
                                                fontFamily: uiProvider.fontFamily,
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                     /*   Text(
                                          d.size,
                                          style: TextStyle(
                                            color: !uiProvider.isDarkMode
                                                ? Colors.black
                                                : customColors.primaryText.withOpacity(.7),
                                            fontFamily: uiProvider.fontFamily,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 18,
                                          ),
                                        ),*/

                                      ],
                                    ),

                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                        ],
                      );
                    },
                  ),
      ),
    );
  }
}
