import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lsc/Models/referral_data.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:provider/provider.dart';

import '../../Models/app_colors.dart';
import '../../Providers/app_localizations.dart';
import '../../Providers/ui_provider.dart';

class ReferralPage extends StatefulWidget {
  const ReferralPage({super.key});

  @override
  _ReferralPageState createState() => _ReferralPageState();
}

class _ReferralPageState extends State<ReferralPage> {
  late Future<Map<String, dynamic>> _referralDataFuture;

  @override
  void initState() {
    super.initState();
    _referralDataFuture = _fetchReferralData();
  }

  Future<Map<String, dynamic>> _fetchReferralData() async {
    final summary = OtherApis.getReferralSummary();
    final users = OtherApis.getReferredUsers();
    final results = await Future.wait([summary, users]);
    return {
      'summary': results[0] as ReferralSummary,
      'users': results[1] as List<ReferredUser>,
    };
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.translate('referral-system')),
        backgroundColor: customColors.secondary,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _referralDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
                child: Text(
                    '${localizations.translate("globalError")}: ${snapshot.error}'));
          }
          if (!snapshot.hasData) {
            return Center(
                child: Text(localizations.translate("no_data_found")));
          }

          final summary = snapshot.data!['summary'] as ReferralSummary;
          final users = snapshot.data!['users'] as List<ReferredUser>;

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {
                _referralDataFuture = _fetchReferralData();
              });
            },
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child:
                      _buildSummaryCard(summary, localizations, customColors),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Text(
                      localizations.translate('referred-users'),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                ),
                if (users.isEmpty)
                  SliverFillRemaining(
                    child: Center(
                      child: Text(
                          localizations.translate('no_users_referred_yet')),
                    ),
                  )
                else
                  SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final user = users[index];
                        return ListTile(
                          title: Text(user.fullName),
                          subtitle: Text(
                              '${localizations.translate('joined-on')}: ${user.joinDate?.split(' ').first ?? ''}'),
                        );
                      },
                      childCount: users.length,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSummaryCard(ReferralSummary summary,
      AppLocalizations localizations, AppColors customColors) {
    return Card(
      margin: const EdgeInsets.all(16.0),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(localizations.translate('your-referral-code'),
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            GestureDetector(
              onTap: () {
                Clipboard.setData(ClipboardData(text: summary.referralCode));
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(
                        localizations.translate('code-copied-to-clipboard'))));
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: customColors.tertiaryBG,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      summary.referralCode,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                    const Icon(Icons.copy, size: 18),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStat(localizations.translate('total-referrals'),
                    summary.totalReferrals.toString()),
                _buildStat(localizations.translate('total-rewards'),
                    'SAR ${summary.totalRewards.toStringAsFixed(2)}'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
