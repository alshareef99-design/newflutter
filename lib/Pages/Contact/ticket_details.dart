import 'package:flutter/material.dart';
import 'package:lsc/Models/ticket.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Providers/app_localizations.dart';

class TicketDetailsPage extends StatelessWidget {
  final Ticket ticket;
  const TicketDetailsPage({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(loc.translate('ticket-details')),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(ticket.subject,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            Text('${loc.translate('status')}: ${ticket.status}'),
            Text('${loc.translate('ticketPriority')}: ${ticket.priority}'),
            if (ticket.inquiryType != null)
              Text(
                  '${loc.translate('customInquiryType')}: ${ticket.inquiryType}'),
            const Divider(height: 30),
            Expanded(
              child: SingleChildScrollView(
                child: Text(ticket.description),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
