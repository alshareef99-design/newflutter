class ReferralSummary {
  final int totalReferrals;
  final double totalRewards;
  final String referralCode;

  ReferralSummary({
    required this.totalReferrals,
    required this.totalRewards,
    required this.referralCode,
  });

  factory ReferralSummary.fromJson(Map<String, dynamic> json) {
    return ReferralSummary(
      totalReferrals: json['total_referrals'] ?? 0,
      totalRewards: (json['total_rewards'] ?? 0.0).toDouble(),
      referralCode: json['referral_code'] ?? '',
    );
  }
}

class ReferredUser {
  final String fullName;
  final String? joinDate;

  ReferredUser({
    required this.fullName,
    this.joinDate,
  });

  factory ReferredUser.fromJson(Map<String, dynamic> json) {
    return ReferredUser(
      fullName: json['full_name'] ?? 'N/A',
      joinDate: json['creation'],
    );
  }
}
