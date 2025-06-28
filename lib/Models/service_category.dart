import 'package:lsc/Models/service_category_files.dart';

class ServiceCategory {
  final String name;
  final String catName;
  final String catNameAr;
  final int hasChildren;
  final String? notes;
  final List<ServiceCategoryFiles> fileNames;

  ServiceCategory({
    required this.name,
    required this.catName,
    required this.catNameAr,
    required this.hasChildren,
    this.notes,
    required this.fileNames,
  });

  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    List<ServiceCategoryFiles> localItems = [];
    if (json["file_names"] != null) {
      for (var itemJson in json["file_names"]) {
        final item = ServiceCategoryFiles.fromJson(itemJson);
        localItems.add(item);
      }
    }
    return ServiceCategory(
      name: json['name'],
      catName: json['cat_name'],
      catNameAr: json['cat_name_ar'] ?? '',
      hasChildren: int.tryParse(json['has_children'].toString()) ??
          json['has_children'] ??
          0,
      notes: json['notes'],
      fileNames: localItems,
    );
  }
}
