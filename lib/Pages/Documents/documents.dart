import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Models/requests.dart';
import 'package:lsc/Models/uploaded_documents.dart';
import 'package:lsc/Pages/Dashboard/services_tabs.dart';
import 'package:lsc/Pages/Dashboard/statics_container.dart';
import 'package:lsc/Pages/Documents/insert_new_document.dart';
import 'package:lsc/Pages/Documents/view_uploaded_document.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'package:lsc/Widgets/icon_button.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Models/paid_invoices.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/noti_provider.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';
import '../../Widgets/custom_alert_dialog.dart';
import '../PreviousInvoices/paid_invoice_item.dart';

class Documents extends StatefulWidget {
  final AdvancedDrawerController controller;

  const Documents({super.key, required this.controller});

  @override
  State<Documents> createState() => _DocumentsState();
}

class _DocumentsState extends State<Documents> {
  List<UploadedDocuments> allDocs = [];
  bool isLoading = false;

  getAllDocuments() async {
    setState(() {
      isLoading = true;
    });
    try {
      List<UploadedDocuments> docs = await OtherApis.getAttachments();
      print("_docs : ${docs.length}");
      setState(() {
        isLoading = false;
        allDocs = docs;
      });
    } catch (ex) {
      print("ex : $ex");
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getAllDocuments();
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
        Provider.of<NotificationProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: !uiProvider.isDarkMode
              ? customColors.secondary
              : customColors.primaryH,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Directionality(
              textDirection:
                  uiProvider.isAr ? TextDirection.ltr : TextDirection.rtl,
              child: Container(
                color: !uiProvider.isDarkMode
                    ? customColors.secondary
                    : customColors.primaryH,
                padding: const EdgeInsets.only(
                    left: 15, right: 15, top: 50, bottom: 15),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        widget.controller.showDrawer();
                      },
                      icon: ValueListenableBuilder<AdvancedDrawerValue>(
                        valueListenable: widget.controller,
                        builder: (_, value, __) {
                          return AnimatedSwitcher(
                            duration: const Duration(milliseconds: 250),
                            child: Semantics(
                              label: 'Menu',
                              onTapHint: 'expand drawer',
                              child: Icon(
                                value.visible ? Icons.clear : Icons.menu,
                                key: ValueKey<bool>(value.visible),
                                color: Colors.white,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        localizations.translate('documents'),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontFamily: 'santo',
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  ],
                ),
              ),
            ),
            Expanded(
              child: Container(
                margin: const EdgeInsets.all(0),
                padding: const EdgeInsets.only(
                  bottom: 5,
                  right: 16,
                  left: 16,
                ),
                decoration: ShapeDecoration(
                  color: uiProvider.isDarkMode
                      ? customColors.secondaryBG
                      : customColors.primaryH,
                  shape: const RoundedRectangleBorder(
                    side: BorderSide(
                        width: 0.50, color: Color.fromRGBO(52, 64, 84, 1)),
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15)),
                  ),
                ),
                child: Container(
                  margin: const EdgeInsets.only(
                    top: 10,
                  ),
                  child: isLoading
                      ? Center(
                          child: CircularProgressIndicator(
                            color: customColors.primaryText,
                          ),
                        )
                      : Column(
                          children: [
                            DefaultButtonWithIcon(
                              btnColor: customColors.secondary,
                              btnSHColor: customColors.secondarySh,
                              icon: PhosphorIcons.plus_circle,
                              textColor: Colors.white,
                              text: localizations.translate("addNewDocument"),
                              textSize: 12,
                              onTap: () async {
                                var a = await showModalBottomSheet(
                                  context: context,
                                  backgroundColor: customColors.secondaryBG,
                                  elevation: 2,
                                  isScrollControlled: true,
                                  shape: const RoundedRectangleBorder(
                                    side: BorderSide(
                                      width: 0.50,
                                      color: Color(0x14344054),
                                    ),
                                    borderRadius: BorderRadius.only(
                                      topRight: Radius.circular(21),
                                      topLeft: Radius.circular(21),
                                    ),
                                  ),
                                  builder: (BuildContext context) {
                                    return Container(
                                      color: Colors.transparent,
                                      height:
                                          MediaQuery.of(context).size.height *
                                              .75,
                                      width: MediaQuery.of(context).size.width,
                                      child: const InsertNewDocument(),
                                    );
                                  },
                                );
                                if (a != null) {
                                  if (a == true) {
                                    showDialog(
                                      barrierColor: Colors.black26,
                                      context: context,
                                      builder: (cont) {
                                        return CustomAlertDialog(
                                          title: localizations
                                              .translate("successComment"),
                                          description: "",
                                          backColor: customColors.secondaryBG,
                                          height: 180,
                                          confirmText:
                                              localizations.translate("itsOk"),
                                          submitColor: customColors.secondary,
                                          textColor: customColors.primaryText,
                                          pop: true,
                                          onConfirm: () {},
                                        );
                                      },
                                    );
                                    getAllDocuments();
                                  } else if (a == false) {
                                    showDialog(
                                      barrierColor: Colors.black26,
                                      context: context,
                                      builder: (cont) {
                                        return CustomAlertDialog(
                                          title: localizations
                                              .translate("globalError"),
                                          description: "",
                                          backColor: customColors.secondaryBG,
                                          height: 180,
                                          confirmText:
                                              localizations.translate("itsOk"),
                                          submitColor: customColors.secondary,
                                          textColor: customColors.primaryText,
                                          pop: true,
                                          onConfirm: () {},
                                        );
                                      },
                                    );
                                  } else {
                                    showDialog(
                                      barrierColor: Colors.black26,
                                      context: context,
                                      builder: (cont) {
                                        return CustomAlertDialog(
                                          title: a,
                                          description: "",
                                          backColor: customColors.secondaryBG,
                                          height: 220,
                                          confirmText:
                                              localizations.translate("itsOk"),
                                          submitColor: customColors.secondary,
                                          textColor: customColors.primaryText,
                                          pop: true,
                                          onConfirm: () {},
                                        );
                                      },
                                    );
                                  }
                                } else {
                                  print("no need to reload");
                                }
                              },
                            ),
                            Expanded(
                              child: ListView.builder(
                                scrollDirection: Axis.vertical,
                                itemCount: allDocs.length,
                                cacheExtent: 9999,
                                padding: const EdgeInsets.all(0),
                                itemBuilder: (BuildContext context, int index) {
                                  return ViewUploadedDocument(
                                    document: allDocs[index],
                                  )
                                      .animate(
                                          delay: Duration(
                                              milliseconds: 80 * index))
                                      .fade(duration: 400.ms)
                                      .slideY(
                                          begin: 0.1, curve: Curves.easeOut);
                                },
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}
