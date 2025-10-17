import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:flutter_phosphor_icons/flutter_phosphor_icons.dart';
import 'package:lsc/Constants/api_config.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/drop_down_item.dart';
import 'package:lsc/Models/ticket.dart';
import 'package:lsc/Pages/Contact/ticket_details.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:lsc/Widgets/MyContainer.dart';
import 'package:lsc/Widgets/custom_app_bar.dart';
import 'package:lsc/Widgets/drop_down_items.dart';
import 'package:lsc/Widgets/global_container.dart';
import 'package:lsc/Widgets/text_field_without_icon.dart';
import 'package:lsc/Widgets/default_button.dart' as custom_btn;
import 'package:url_launcher/url_launcher.dart';

class ContactUsPage extends StatefulWidget {
  final AdvancedDrawerController? controller;
  const ContactUsPage({super.key, this.controller});

  @override
  State<ContactUsPage> createState() => _ContactUsPageState();
}

class _ContactUsPageState extends State<ContactUsPage> {
  bool loading = true;
  List<Ticket> tickets = [];
  final _subjectController = TextEditingController();
  final _descController = TextEditingController();
  String? _priority;
  String? _inquiryType;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final data = await OtherApis.getTickets();
    setState(() {
      tickets = data;
      loading = false;
    });
  }

  Future<void> _submitTicket() async {
    if (_subjectController.text.isEmpty ||
        _descController.text.isEmpty ||
        _priority == null ||
        _inquiryType == null) return;
    setState(() {
      loading = true;
    });
    final success = await OtherApis.createTicket({
      "subject": _subjectController.text,
      "priority": _priority,
      "custom_inquiry_type": _inquiryType,
      "description": _descController.text,
      "status": "Open"
    });
    if (success) {
      _subjectController.clear();
      _descController.clear();
      _priority = null;
      _inquiryType = null;
      await _load();
    }
    setState(() {
      loading = false;
    });
  }

  void _launchPhone() async {
    final Uri phoneUri = Uri(scheme: 'tel', path: '920015419');
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  void _launchWhatsApp() async {
    final Uri whatsappUri = Uri.parse('https://wa.me/966920015419');
    if (await canLaunchUrl(whatsappUri)) {
      await launchUrl(whatsappUri, mode: LaunchMode.externalApplication);
    }
  }

  void _launchEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: ApiConfig.supportEmail,
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: CustomAppBar(
        title: 'contact-us'.tr,
        actions: [
          MyContainer(
            margin: EdgeInsets.symmetric(horizontal: 10),
            //  shape: const CircleBorder(),
            //  extendedPadding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
            decoration: BoxDecoration(
              color: colors.secondary,
              borderRadius: BorderRadius.circular(16),
            ),
            padding: EdgeInsets.symmetric(horizontal: 5, vertical: 5),
            onTap: () {
              _openAddSheet();
            },
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, color: Colors.white),
                SizedBox(width: 5),
                Text('addTicket'.tr, style: TextStyle(color: Colors.white)),
              ],
            ),
          ),
        ],
      ),
/*      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
      //persistentFooterAlignment: AlignmentDirectional.centerEnd,
      floatingActionButton: MyContainer(
        margin: EdgeInsets.only(top: 40),
        //  shape: const CircleBorder(),
        //  extendedPadding: EdgeInsets.symmetric(horizontal: 5, vertical: 0),
        decoration: BoxDecoration(
          color: colors.secondary,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        onTap: () {
          _openAddSheet();
        },
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.add, color: Colors.white),
            SizedBox(width: 5),
            Text('addTicket'.tr, style: TextStyle(color: Colors.white)),
          ],
        ),
      ),*/
      body: GlobalContainer(
        child: loading
            ? Center(
                child: CircularProgressIndicator(color: colors.primaryText))
            : Column(
                children: [
                  const SizedBox(height: 10),
                  Expanded(
                    child: tickets.isEmpty
                        ? Center(
                            child: Text(loc.translate('noData'),
                                style: TextStyle(color: colors.primaryText)))
                        : ListView.builder(
                            itemCount: tickets.length,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            itemBuilder: (c, i) =>
                                _ticketCard(tickets[i], colors, loc),
                          ),
                  )
                ],
              ),
      ),
      bottomSheet: Container(
        padding: EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 10,
              offset: Offset(0, -5),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'contact-us'.tr,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 16),
            Row(
              children: [
                Row(
                  children: [
                    InkWell(
                      onTap: _launchWhatsApp,
                      child: const Icon(PhosphorIcons.whatsapp_logo, size: 20),
                    ),
                    SizedBox(width: 2),
                    InkWell(
                      onTap: _launchPhone,
                      child: const Icon(Icons.phone, size: 20),
                    ),
                    SizedBox(width: 8),
                    InkWell(
                      onTap: _launchPhone,
                      child: const Text(
                        '920015419',
                        style: TextStyle(fontSize: 16),
                        overflow: TextOverflow.clip,
                      ),
                    ),
                  ],
                ),
                SizedBox(width: 12),
                Row(
                  children: [
                    InkWell(
                      onTap: _launchEmail,
                      child: const Icon(Icons.email, size: 20),
                    ),
                    SizedBox(width: 8),
                    InkWell(
                      onTap: _launchEmail,
                      child: Text(
                        ApiConfig.supportEmail,
                        style: TextStyle(fontSize: 16),
                        overflow: TextOverflow.clip,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 16),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _ticketCard(Ticket t, AppColors colors, AppLocalizations loc) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => TicketDetailsPage(ticket: t)),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          gradient: getCardGradient(context),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: colors.tertiaryBG.withOpacity(.1),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.subject,
                    style: TextStyle(
                      color: colors.primaryText,
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${loc.translate('status')}: ${t.status}',
                    style: TextStyle(color: colors.secondaryText, fontSize: 12),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${loc.translate('ticketPriority')}: ${t.priority}',
                    style: TextStyle(color: colors.secondaryText, fontSize: 12),
                  ),
                  if (t.inquiryType != null) const SizedBox(height: 2),
                  if (t.inquiryType != null)
                    Text(
                      '${loc.translate('customInquiryType')}: ${t.inquiryType}',
                      style:
                          TextStyle(color: colors.secondaryText, fontSize: 12),
                    ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(AppColors colors, AppLocalizations loc, BuildContext ctx) {
    return Container(
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: [
        TextFieldWithoutIcon(
          controller: _subjectController,
          text: 'ticketSubject'.tr,
          onTextChange: () {},
/*          decoration:
              InputDecoration(labelText: loc.translate('ticketSubject')),*/
        ),
        const SizedBox(height: 8),
        DropDownItems(
          initialValue: _priority ?? '',
          title: 'ticketPriority'.tr,
          items: ["مستوى عالي", "متوسط", "منخفض"]
              .map((e) => DropDownItem(name: e, data: e, id: e))
              .toList(),
          onChange: (v) {
            setState(() => _priority = v);
          },
          onSave: (v) {},
        ),
        const SizedBox(height: 8),
        DropDownItems(
          initialValue: _inquiryType ?? '',
          title: 'customInquiryType'.tr,
          items: [
            "اضافة استشارة(اذكر عدد الاستشارات المطلوبة)",
            "مبيعات",
            "اقتراح",
            "شكوى",
            "دعم فني",
            "أخرى"
          ].map((e) => DropDownItem(name: e, data: e, id: e)).toList(),
          onChange: (v) {
            setState(() => _inquiryType = v);
          },
          onSave: (v) {},
        ),
        const SizedBox(height: 8),
        TextFieldWithoutIcon(
          controller: _descController,
          text: 'ticketDescription'.tr,
          minLines: 4,
          onTextChange: (v) {},
        ),
        const SizedBox(height: 10),
        custom_btn.DefaultButton(
          text: loc.translate('ticketSubmitButton'),
          btnColor: colors.secondary,
          btnSHColor: Colors.transparent,
          onTap: () {
            Navigator.pop(ctx);
            _submitTicket();
          },
        ),
      ]),
    );
  }

  void _openAddSheet() {
    final colors = Theme.of(context).extension<AppColors>()!;
    final loc = AppLocalizations.of(context)!;
    showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: colors.secondaryBG,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20), topRight: Radius.circular(20)),
        ),
        builder: (ctx) {
          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: SingleChildScrollView(
              child: _buildForm(colors, loc, ctx),
            ),
          );
        });
  }
}
