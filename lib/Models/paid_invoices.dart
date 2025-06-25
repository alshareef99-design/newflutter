
class PaidInvoices {
  final double total;

  final String currency;
  final String creation;
  final String print_format;
  final String item;

  PaidInvoices({
    required this.total,
    required this.currency,
    required this.creation,
    required this.print_format,
    required this.item,
  });

  factory PaidInvoices.fromJson(Map<String, dynamic> json) {
    return PaidInvoices(
      total: json['total']??0,
      currency: json['currency']??"",
      creation: json['creation']??"",
      print_format: json['print_format']??"",
      item: json['item']??"",
    );
  }
}
