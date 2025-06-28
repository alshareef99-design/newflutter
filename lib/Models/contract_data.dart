class ContractData {
  final String title;
  final String contractTerms;
  final String companySignature;

  ContractData({
    required this.title,
    required this.contractTerms,
    required this.companySignature,
  });

  factory ContractData.fromJson(Map<String, dynamic> json) {
    return ContractData(
      title: json['title'] ?? '',
      contractTerms: json['contract_terms'] ?? '',
      companySignature: json['company_signature'] ?? '',
    );
  }
}
