class SubscriptionPlan {
  final String subscriptionPlan;
  final String planNameAr;
  final double planFees;
  final String status;
  final DateTime invoiceStartDate;
  final DateTime invoiceEndDate;
  final int consultationHrs;
  final int remainingConsultationHrs;
  final int casesHrs;
  final int remainingCasesHrs;
  final int legalServicesHrs;
  final int remainingLegalServicesHrs;
  final int totalHours;
  final int remainingHours;
  final List<String> allowedServices;

  SubscriptionPlan({
    required this.subscriptionPlan,
    required this.planNameAr,
    required this.planFees,
    required this.status,
    required this.invoiceStartDate,
    required this.invoiceEndDate,
    required this.consultationHrs,
    required this.remainingConsultationHrs,
    required this.casesHrs,
    required this.remainingCasesHrs,
    required this.legalServicesHrs,
    required this.remainingLegalServicesHrs,
    required this.totalHours,
    required this.remainingHours,
    required this.allowedServices,
  });

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      subscriptionPlan: json['subscription_plan'] ?? '',
      planNameAr: json['plan_name_ar'] ?? '',
      status: json['status'] ?? '',
      planFees: double.parse(json['plan_fees'].toString()),
      invoiceStartDate: DateTime.parse(json['invoice_start_date'].toString()),
      invoiceEndDate: DateTime.parse(json['invoice_end_date'].toString()),
      consultationHrs: int.parse(json['consultation_hrs'].toString()),
      remainingConsultationHrs:
          int.parse(json['remaining_consultation_hrs'].toString()),
      casesHrs: int.parse(json['cases_hrs'].toString()),
      remainingCasesHrs: int.parse(json['remaining_cases_hrs'].toString()),
      legalServicesHrs: int.parse(json['legal_services_hrs'].toString()),
      remainingLegalServicesHrs:
          int.parse(json['remaining_legal_services_hrs'].toString()),
      totalHours: int.parse(json['total_hours'].toString()),
      remainingHours: int.parse(json['remaining_hours'].toString()),
      allowedServices: List<String>.from(json['allowed_services'] ?? []),
    );
  }

  int get remainingDays {
    final now = DateTime.now();
    return invoiceEndDate.difference(now).inDays;
  }

  bool get isActive {
    return status.toLowerCase() == 'فعال' &&
        DateTime.now().isBefore(invoiceEndDate);
  }

  Map<String, dynamic> toJson() {
    return {
      'subscription_plan': subscriptionPlan,
      'plan_name_ar': planNameAr,
      'plan_fees': planFees,
      'status': status,
      'invoice_start_date': invoiceStartDate.toIso8601String(),
      'invoice_end_date': invoiceEndDate.toIso8601String(),
      'consultation_hrs': consultationHrs,
      'remaining_consultation_hrs': remainingConsultationHrs,
      'cases_hrs': casesHrs,
      'remaining_cases_hrs': remainingCasesHrs,
      'legal_services_hrs': legalServicesHrs,
      'remaining_legal_services_hrs': remainingLegalServicesHrs,
      'total_hours': totalHours,
      'remaining_hours': remainingHours,
      'allowed_services': allowedServices,
    };
  }
}
