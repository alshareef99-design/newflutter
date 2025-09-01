import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/requests.dart';
import 'package:lsc/Models/uploaded_documents.dart';
import 'package:lsc/Pages/Dashboard/services_tabs.dart';
import 'package:lsc/Pages/Dashboard/statics_container.dart';
import 'package:lsc/Pages/Documents/insert_new_document.dart';
import 'package:lsc/Pages/Documents/view_uploaded_document.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'package:lsc/Widgets/custom_app_bar.dart';
import 'package:lsc/Widgets/global_container.dart';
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
  final AdvancedDrawerController? controller;

  const Documents({super.key,  this.controller});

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
       appBar: CustomAppBar(title: 'documents'.tr,),
      body: GlobalContainer(
        withColor: false,
        child: isLoading
            ? Center(
                child: CircularProgressIndicator(
                  color: customColors.primaryText,
                ),
              )
            : Column(
                children: [

                  Expanded(
                    child: ListView.builder(
                      scrollDirection: Axis.vertical,
                      itemCount: allDocs.length,
                      cacheExtent: 9999,
                      padding: const EdgeInsets.all(20),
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
      bottomSheet: Container(
        decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
          boxShadow: CupertinoContextMenu.kEndBoxShadow
        ),

        child: Padding(
          padding: const EdgeInsets.all(15),
          child: DefaultButtonWithIcon(
            btnColor: customColors.secondary,
            btnSHColor: customColors.secondarySh,
            icon: PhosphorIcons.plus_circle,
            textColor: Colors.white,
            text: localizations.translate("addNewDocument"),
            textSize: 16,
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
        ),
      ),
    );
  }
}
