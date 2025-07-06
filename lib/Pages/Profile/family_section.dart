import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:lsc/Helper/utilities.dart';
import 'package:lsc/Models/app_colors.dart';
import 'package:lsc/Models/family_member.dart';
import 'package:lsc/Pages/Profile/add_family_member.dart';
import 'package:lsc/Providers/app_localizations.dart';
import 'package:lsc/Providers/ui_provider.dart';
import 'package:lsc/Tunnels/other_apis.dart';
import 'package:provider/provider.dart';

class FamilySection extends StatefulWidget {
  const FamilySection({super.key});

  @override
  State<FamilySection> createState() => _FamilySectionState();
}

class _FamilySectionState extends State<FamilySection> {
  bool _isLoading = true;
  bool _hasError = false;
  List<FamilyMember> _family = [];

  @override
  void initState() {
    super.initState();
    _fetchFamilyData();
  }

  Future<void> _fetchFamilyData() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final list = await OtherApis.getFamilyData();
      if (!mounted) return;
      setState(() {
        _family = list;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _refresh() async {
    await _fetchFamilyData();
  }

  @override
  Widget build(BuildContext context) {
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    final customColors = Theme.of(context).extension<AppColors>()!;

    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (!uiProvider.isAr) ...[
                _buildAddButton(customColors, uiProvider, localizations),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Text(
                  localizations.translate('familyData'),
                  textAlign: uiProvider.isAr ? TextAlign.right : TextAlign.left,
                  style: TextStyle(
                    fontFamily: uiProvider.fontFamily,
                    color: customColors.primaryText,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              if (uiProvider.isAr) ...[
                const SizedBox(width: 12),
                _buildAddButton(customColors, uiProvider, localizations),
              ],
            ],
          ),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: customColors.primaryH,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: customColors.primaryH, width: 0.5),
              boxShadow: [
                BoxShadow(
                  color: customColors.tertiaryText.withOpacity(.15),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: _isLoading
                ? SizedBox(
                    height: 100,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: customColors.primaryText,
                      ),
                    ),
                  )
                : _hasError
                    ? Text(localizations.translate('errorLoadingData'))
                    : _family.isEmpty
                        ? Text(
                            localizations.translate('noFamilyMembers'),
                            textAlign: TextAlign.center,
                          )
                        : Wrap(
                            spacing: 12,
                            runSpacing: 16,
                            alignment: WrapAlignment.center,
                            children: _family
                                .map((member) => _FamilyCard(member))
                                .toList(),
                          ),
          ),
        ],
      ),
    ).animate().fade(duration: 400.ms).slideY(begin: 0.05);
  }

  Widget _buildAddButton(AppColors customColors, UiProvider uiProvider,
      AppLocalizations localizations) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: customColors.secondary, // blue like app
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      onPressed: () async {
        final bool? added = await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => const AddFamilyMemberPage(),
          ),
        );
        if (added == true) {
          _refresh();
        }
      },
      child: Text(
        localizations.translate('addFamilyMember'),
        style: TextStyle(
          fontFamily: uiProvider.fontFamily,
          color: Colors.white,
          fontSize: 14,
        ),
      ),
    );
  }
}

class _FamilyCard extends StatelessWidget {
  final FamilyMember member;
  const _FamilyCard(this.member);

  @override
  Widget build(BuildContext context) {
    final customColors = Theme.of(context).extension<AppColors>()!;
    final uiProvider = Provider.of<UiProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    TextStyle labelStyle = TextStyle(
      fontFamily: uiProvider.fontFamily,
      color: customColors.tertiaryText,
      fontSize: 14,
      fontWeight: FontWeight.w400,
    );

    TextStyle valueStyle = TextStyle(
      fontFamily: uiProvider.fontFamily,
      color: customColors.primaryText,
      fontSize: 16,
      fontWeight: FontWeight.w500,
    );

    // Use a wider card that takes almost full width
    return Container(
      width: MediaQuery.of(context).size.width * 0.85,
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        gradient: getCardGradient(context),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: customColors.tertiaryText.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Relation type header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: customColors.secondary.withOpacity(0.2),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Text(
              localizations.translate(member.relationType ?? '-'),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: uiProvider.fontFamily,
                color: customColors.secondary,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          ),

          // Info fields
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildInfoRow(
                    Icons.person,
                    localizations.translate('nameArabic'),
                    member.nameAr ?? '-',
                    labelStyle,
                    valueStyle),
                const SizedBox(height: 12),
                _buildInfoRow(
                    Icons.person_outline,
                    localizations.translate('nameEnglish'),
                    member.nameEn ?? '-',
                    labelStyle,
                    valueStyle),
                const SizedBox(height: 12),
                _buildInfoRow(
                    Icons.badge_outlined,
                    localizations.translate('nationalId'),
                    member.nationalId ?? '-',
                    labelStyle,
                    valueStyle),
                const SizedBox(height: 12),
                _buildInfoRow(
                    Icons.public,
                    localizations.translate('nationality'),
                    member.nationality ?? '-',
                    labelStyle,
                    valueStyle),
                const SizedBox(height: 12),
                _buildInfoRow(
                    Icons.calendar_today,
                    localizations.translate('dateOfBirth'),
                    member.dateOfBirth ?? '-',
                    labelStyle,
                    valueStyle),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value,
      TextStyle labelStyle, TextStyle valueStyle) {
    return Row(
      children: [
        Icon(icon, size: 18, color: labelStyle.color),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: labelStyle,
            textAlign: TextAlign.start,
          ),
        ),
        Expanded(
          flex: 3,
          child: Text(
            value,
            style: valueStyle,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    );
  }
}
