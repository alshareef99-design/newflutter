import 'package:flutter/material.dart';
import 'package:flutter_advanced_drawer/flutter_advanced_drawer.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/ticket.dart';
import 'package:lsc/Pages/Contact/ticket_details.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:provider/provider.dart';
import 'package:lsc/Widgets/default_button.dart' as custom_btn;

class ContactUsPage extends StatefulWidget {
  final AdvancedDrawerController controller;
  const ContactUsPage({super.key, required this.controller});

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

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final colors = Theme.of(context).extension<AppColors>()!;
    final loc = AppLocalizations.of(context)!;
    final isAR = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: FloatingActionButton(
        shape: const CircleBorder(),
        onPressed: () {
          _openAddSheet();
        },
        child: const Icon(Icons.add),
      ),
      body: Container(
        decoration: BoxDecoration(
          color: !uiProvider.isDarkMode ? colors.secondary : colors.tertiaryBG,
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
                        icon: const Icon(
                          Icons.menu,
                          color: Colors.white,
                        ),
                        onPressed: () => widget.controller.showDrawer(),
                      ),
                      Text(
                        loc.translate('contact-us'),
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'santo'),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        icon: const Icon(
                          Icons.add_circle_outline,
                          size: 31,
                          color: Colors.white,
                        ),
                        onPressed: _openAddSheet,
                      )
                    ]),
              ),
            ),
            Expanded(
              child: Container(
                padding: const EdgeInsets.only(bottom: 5, right: 16, left: 16),
                decoration: ShapeDecoration(
                  color: colors.primaryH,
                  shape: const RoundedRectangleBorder(
                    side: BorderSide(width: .5, color: Color(0xFF344054)),
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(15),
                        topRight: Radius.circular(15)),
                  ),
                ),
                child: loading
                    ? Center(
                        child: CircularProgressIndicator(
                            color: colors.primaryText))
                    : Column(
                        children: [
                          const SizedBox(height: 10),
                          Expanded(
                            child: tickets.isEmpty
                                ? Center(
                                    child: Text(loc.translate('noData'),
                                        style: TextStyle(
                                            color: colors.primaryText)))
                                : ListView.builder(
                                    itemCount: tickets.length,
                                    padding: const EdgeInsets.symmetric(
                                        vertical: 16),
                                    itemBuilder: (c, i) =>
                                        _ticketCard(tickets[i], colors, loc),
                                  ),
                          )
                        ],
                      ),
              ),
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
          gradient: getCardGradient(context),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: colors.primarySh.withOpacity(.1),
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
        //    color: colors.tertiaryBG,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(children: [
        TextField(
          controller: _subjectController,
          decoration:
              InputDecoration(labelText: loc.translate('ticketSubject')),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _priority,
          decoration:
              InputDecoration(labelText: loc.translate('ticketPriority')),
          items: ["مستوى عالي", "متوسط", "منخفض"]
              .map((e) => DropdownMenuItem(value: e, child: Text(e)))
              .toList(),
          onChanged: (v) {
            setState(() => _priority = v);
          },
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _inquiryType, 
          decoration:
               InputDecoration(labelText: loc.translate('customInquiryType')),
          items: [ "اضافة استشارة(اذكر عدد الاستشارات المطلوبة)", "مبيعات", "اقتراح", "شكوى", "دعم فني", "أخرى"]
              .map((e) => DropdownMenuItem(
                  value: e, child: Text(translateCategoryNameString(ctx, e))))
              .toList(),
          onChanged: (v) {
            setState(() => _inquiryType = v);
          },
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _descController,
          maxLines: 4,
          decoration:
              InputDecoration(labelText: loc.translate('ticketDescription')),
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
