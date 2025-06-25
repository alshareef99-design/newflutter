import 'package:file_picker/file_picker.dart';

class ServiceCategoryFiles {
  final String fileName;

  final bool isRequired;
  final bool isMultiple;
  PlatformFile? file;

  ServiceCategoryFiles({
    required this.fileName,
    required this.isRequired,
    required this.isMultiple,
    this.file,
  });

  factory ServiceCategoryFiles.fromJson(Map<String, dynamic> json) {
    return ServiceCategoryFiles(
      fileName: json['file_name'],
      isRequired: int.parse(json['is_required'].toString()) == 1,
      isMultiple: int.parse(json['is_multiple'].toString()) == 1,
    );
  }
}
