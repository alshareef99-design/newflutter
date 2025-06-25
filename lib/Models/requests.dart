import 'package:lsc/Models/request_comment.dart';

class Requests {
  final int? id;
  final String name;
  final String? client;
  final String? status;
  final String? item;
  final String transactionType;
  final String? customCategoryPath;
  final String? creation;
  final String? title;
  final String? description;

   final List<RequestComment>  comments;

  Requests({
    required this.id,
    required this.name,
    this.client,
    this.status,
    this.item,this.customCategoryPath,
    required this.transactionType,
    this.creation,
    this.title,
    this.description,
    required this.comments,
  });

  factory Requests.fromJson(Map<String, dynamic> json) {
    List<RequestComment> localItems = [];
    if (json["comments"] != null) {
      for (var itemJson in json["comments"]) {
        final item = RequestComment.fromJson(itemJson);
        localItems.add(item);
      }
    }
    return Requests(
      id: json['id'] ?? 0,
      name: json['name']  ,
      client: json['client']  ,
      status: json['status'] ,
      item: json['item']  ,
      customCategoryPath: json["custom_category_path"],
      transactionType: json['transaction_type'] ,
      creation: json['creation']  ,
      title: json['title']  ,
      description: json['description'] ,
      comments: localItems,
    );
  }
}
