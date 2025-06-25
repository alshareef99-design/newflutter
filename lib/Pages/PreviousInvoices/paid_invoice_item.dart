import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:intl/intl.dart' as formats;
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/paid_invoices.dart';
import 'package:lsc/Widgets/icon_button.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/noti_provider.dart';
import '../../Providers/ui_provider.dart';
import '../../Providers/user_provider.dart';

class PaidInvoiceItem extends StatefulWidget {
  final PaidInvoices invoice;

  const PaidInvoiceItem({super.key, required this.invoice});

  @override
  State<PaidInvoiceItem> createState() => _PaidInvoiceItemState();
}

class _PaidInvoiceItemState extends State<PaidInvoiceItem> {
  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final userProvider =
        Provider.of<PermissionsProvider>(context, listen: true);
    final notiProvider =
        Provider.of<NotificationProvider>(context, listen: false);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return Column(
      children: [
        SizedBox(
          width: MediaQuery.of(context).size.width,
          child: Card(
            elevation: 2,
            color: !uiProvider.isDarkMode
                ? customColors.tertiaryBG
                : customColors.primaryText,
            child: Container(
              width: 260,
              padding: const EdgeInsets.all(15),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.invoice.item,
                        style: TextStyle(
                          color: !uiProvider.isDarkMode
                              ? customColors.onPrimary
                              : customColors.tertiaryBG,
                          fontFamily: uiProvider.fontFamily,
                          fontWeight: FontWeight.w600,
                          fontSize: 20,
                        ),
                      ),
                      SizedBox(
                        width: 120,
                        child: DefaultButtonWithIcon(
                          text: localizations.translate("printInvoice"),
                          textColor:  !uiProvider.isDarkMode
                              ? Colors.white
                              : customColors.primaryText,
                          onTap: () async{
                            RegExp regExp = RegExp(r'name=([A-Za-z0-9\-]+)');
                            Match? match = regExp.firstMatch(widget.invoice.print_format);
                            if (match != null) {
                              String invoiceNumber = match.group(1)!;
                              viewFile(invoiceNumber);
                            }
                          },
                          btnColor: !uiProvider.isDarkMode
                              ? customColors.secondary
                              :  customColors.tertiaryBG.withOpacity(.8),
                          btnSHColor:  !uiProvider.isDarkMode
                              ? customColors.secondary.withOpacity(.8)
                              : customColors.tertiaryBG.withOpacity(.8),
                          icon: PhosphorIcons.printer,
                          margin: EdgeInsets.all(0),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "${widget.invoice.total.toString()} ${widget.invoice.currency}",
                        style: TextStyle(
                          color:  !uiProvider.isDarkMode
                              ? customColors.onPrimary.withOpacity(.6)
                              : customColors.tertiaryBG.withOpacity(.6),
                          fontFamily: uiProvider.fontFamily,
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        formats.DateFormat(
                                'dd-MMM-yyyy', uiProvider.isAr ? 'ar' : 'en')
                            .format(DateTime.parse(
                                widget.invoice.creation.toString())),
                        style: TextStyle(
                          color:!uiProvider.isDarkMode
                              ? customColors.onPrimary.withOpacity(.6)
                              :  customColors.tertiaryBG.withOpacity(.6),
                          fontFamily: uiProvider.fontFamily,
                          fontWeight: FontWeight.w600,
                          fontSize: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 15,
                  )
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
  }
}
