import 'package:flutter/material.dart';
import 'package:lsc/Constants/api_config.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/ticket.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:lsc/Widgets/custom_app_bar.dart';
import 'package:lsc/Widgets/global_container.dart';

class TicketDetailsPage extends StatelessWidget {
  final Ticket ticket;
  const TicketDetailsPage({super.key, required this.ticket});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).extension<AppColors>()!;
    final loc = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: CustomAppBar(
        title:'ticket-details'.tr,
      ),
      body: GlobalContainer(
        child: Padding(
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ticket.description),
                      const SizedBox(height: 24),

                      // Enhanced Comments Section
                      if (ticket.comments.isNotEmpty) ...[
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: colors.secondary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.comment,
                                      color: colors.secondary, size: 20),
                                  const SizedBox(width: 8),
                                  Text(
                                    loc.translate('comments'),
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: colors.primaryText,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              const Divider(height: 1),
                              const SizedBox(height: 8),
                              ...ticket.comments.map((comment) =>
                                  _buildCommentCard(comment, colors, context)),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCommentCard(
      TicketComment comment, AppColors colors, BuildContext context) {
    final isSystemComment = ApiConfig.isSupportDomain(comment.by);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isSystemComment
            ? colors.secondary.withOpacity(0.05)
            : colors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSystemComment
              ? colors.secondary.withOpacity(0.2) ?? Colors.grey
              : colors.primary.withOpacity(0.2) ?? Colors.grey,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor:
                    isSystemComment ? colors.secondary : colors.primary,
                child: Icon(
                  isSystemComment ? Icons.support_agent : Icons.person,
                  color: Colors.white,
                  size: 16,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  comment.by,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: colors.primaryText,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          Html(
            data: comment.comment,
            style: {
              "body": Style(
                margin: Margins.zero,
                padding: HtmlPaddings.zero,
                fontSize: FontSize(14),
                color: colors.primaryText,
              ),
            },
          ),
        ],
      ),
    );
  }
}
