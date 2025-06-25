
class DropDownItem {
  final String id;
  final String name;
  dynamic data;

  DropDownItem({required this.id, required this.name, this.data});

  factory DropDownItem.fromJson(Map<String, dynamic> json) {
    return DropDownItem(
      id: json['id'] ,
      name: json['name'],
      data: json['data'],
    );
  }
}
