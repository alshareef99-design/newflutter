class Plans {
  final String name;
  final String planName;
  final String currency;
  final String item;
  final String priceDetermination;
  final double cost;
  final String? billingInterval;
  final int? billingIntervalCount;
  final String? productPriceId;
  final String? paymentGateway;
  final String? costCenter;
  final int customTotalHrs;
  final int customTotalHrsCases;
  final int customTotalHrsLegalServices;
  final int customTotalPlanHrs;
  final String? customPlanRequiries;
  final String? planRequiries;
  final List<String> allowed_services;

  Plans({
    required this.name,
    required this.planName,
    required this.currency,
    required this.item,
    required this.priceDetermination,
    required this.cost,
    this.billingInterval,
    this.billingIntervalCount,
    this.productPriceId,
    this.paymentGateway,
    this.costCenter,
    this.planRequiries,
    required this.customTotalHrs,
    required this.customTotalHrsCases,
    required this.customTotalHrsLegalServices,
    required this.customTotalPlanHrs,
    required this.allowed_services,
    this.customPlanRequiries,
  });

  factory Plans.fromJson(Map<String, dynamic> json) {
    List<String> items = [];

    if (json["allowed_services"] != null) {
      for (var itemJson in json["allowed_services"]) {
        items.add(itemJson["service_name"]);
      }
    }

    return Plans(
        name: json['name'] ?? '',
        planName: json['plan_name'] ?? '',
        currency: json['currency'] ?? '',
        item: json['item'] ?? '',
        priceDetermination: json['price_determination'] ?? '',
        cost: (json['cost'] ?? 0).toDouble(),
        billingInterval: json['billing_interval'],
        billingIntervalCount: json['billing_interval_count'],
        productPriceId: json['product_price_id'],
        paymentGateway: json['payment_gateway'],
        costCenter: json['cost_center'],
        customTotalHrs: int.tryParse(json['custom_total_hrs'].toString()) ?? 0,
        customTotalHrsCases:
            int.tryParse(json['custom_total_hrs_cases'].toString()) ?? 0,
        customTotalHrsLegalServices:
            int.tryParse(json['custom_total_hrs_legal_services'].toString()) ??
                0,
        customTotalPlanHrs:
            int.tryParse(json['custom_total_plan_hrs'].toString()) ?? 0,
        customPlanRequiries: json['custom_plan_requiries'],
        planRequiries: json['plan_requiries'],
        allowed_services: items);
  }
}
