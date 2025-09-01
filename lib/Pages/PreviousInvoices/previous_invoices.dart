import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/requests.dart';
import 'package:lsc/Pages/Dashboard/services_tabs.dart';
import 'package:lsc/Pages/Dashboard/statics_container.dart';
import 'package:lsc/Pages/PreviousInvoices/paid_invoice_item.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Tunnels/services_apis.dart';
import 'package:lsc/Widgets/custom_app_bar.dart';
import 'package:lsc/Widgets/global_container.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Models/paid_invoices.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/noti_provider.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';

class PreviousInvoices extends StatefulWidget {
  final AdvancedDrawerController? controller;

  const PreviousInvoices({super.key,  this.controller});

  @override
  State<PreviousInvoices> createState() => _PreviousInvoicesState();
}

class _PreviousInvoicesState extends State<PreviousInvoices> {
  List<PaidInvoices> allInvoices = [];
  bool isLoading = false;

  Future<void> getAllPaidInvoices() async {
    setState(() {
      isLoading = true;
    });
    try {
      List<PaidInvoices> invoices = await OtherApis.getPaidInvoices();
      setState(() {
        isLoading = false;
        allInvoices = invoices;
      });
    } catch (ex) {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    getAllPaidInvoices();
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
      backgroundColor: customColors.primaryH,
      appBar: CustomAppBar(title: 'previous-invoices'.tr,),
      body: GlobalContainer(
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
              : RefreshIndicator(
                  onRefresh: getAllPaidInvoices,
                  color: customColors.secondary,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    scrollDirection: Axis.vertical,
                    itemCount: allInvoices.length,
                    cacheExtent: 9999,
                    padding: const EdgeInsets.only(top: 4),
                    itemBuilder: (BuildContext context, int index) {
                      return PaidInvoiceItem(
                        invoice: allInvoices[index],
                      )
                          .animate(
                              delay: Duration(milliseconds: 80 * index))
                          .fade(duration: 400.ms)
                          .slideY(begin: 0.1, curve: Curves.easeOut);
                    },
                  ),
                ),
        ),
      ),
    );
  }
}
