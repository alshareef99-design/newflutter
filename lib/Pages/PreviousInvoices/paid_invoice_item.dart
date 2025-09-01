import 'package:flutter/material.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:intl/intl.dart' as formats;
import 'package:lsc/Constants/colors_schema.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/paid_invoices.dart';
import 'package:lsc/Widgets/icon_button.dart';
import 'package:lsc/Widgets/icon_view.dart';
import 'package:provider/provider.dart';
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      child: Container(
        decoration: BoxDecoration(
          gradient: getCardGradient(context) ,
          border: Border.all(color: customColors.hintPrimary),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: customColors.tertiaryText.withOpacity(.25),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  if(widget.invoice.item=='الذهبية'||widget.invoice.item=='gold')
                  Image.asset('assets/Images/image_sub.png',height: 66,)
                  else Image.asset('assets/Images/silver_icon.png',height: 66,),
                  SizedBox(width: 10,),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.invoice.item,
                        style: TextStyle(
                          color: !uiProvider.isDarkMode
                              ? customColors.primary
                              : customColors.tertiaryBG,
                          fontFamily: uiProvider.fontFamily,
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        "${widget.invoice.total.toString()} ${widget.invoice.currency}",
                        style: TextStyle(
                          color: !uiProvider.isDarkMode
                              ? customColors.secondaryText
                              : customColors.tertiaryBG.withOpacity(.8),
                          fontFamily: uiProvider.fontFamily,
                          fontWeight: FontWeight.w600,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              Divider(color: OldLightMode.hintPrimary,),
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
                                DateTime.parse(widget.invoice.creation.toString())),
                        style: TextStyle(
                          color: !uiProvider.isDarkMode
                              ? customColors.secondaryText
                              : customColors.tertiaryBG.withOpacity(.8),
                          fontFamily: uiProvider.fontFamily,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: 120,
                    child: DefaultButtonWithIcon(
                      text: localizations.translate("printInvoice"),
                      textColor: !uiProvider.isDarkMode
                          ? Colors.white
                          : customColors.primaryText,
                      onTap: () async {
                        viewFile(widget.invoice.print_format);
                      },
                      btnColor: !uiProvider.isDarkMode
                          ? customColors.secondary
                          : customColors.tertiaryBG.withOpacity(.8),
                      btnSHColor: !uiProvider.isDarkMode
                          ? customColors.secondary.withOpacity(.8)
                          : customColors.tertiaryBG.withOpacity(.8),
                      icon: PhosphorIcons.printer,
                      textSize: 18,
                      margin: const EdgeInsets.all(0),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
