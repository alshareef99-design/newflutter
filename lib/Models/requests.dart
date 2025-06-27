import 'package:lsc/Models/request_comment.dart';

class Requests {
  String? name;
  String? owner;
  String? creation;
  String? modified;
  String? modifiedBy;
  int? docstatus;
  String? parent;
  String? parentfield;
  String? parenttype;
  int? idx;
  String? status;
  String? client;
  String? subject;
  String? description;
  String? raisedBy;
  String? namingSeries;
  String? serviceType;
  String? service;
  String? date;
  String? title;
  String? breadCrumb;
  String? transactionType;
  String? customCategory;
  String? customCategoryPath;
  String? item;

  Requests({
    this.name,
    this.owner,
    this.creation,
    this.modified,
    this.modifiedBy,
    this.docstatus,
    this.parent,
    this.parentfield,
    this.parenttype,
    this.idx,
    this.status,
    this.client,
    this.subject,
    this.description,
    this.raisedBy,
    this.namingSeries,
    this.serviceType,
    this.service,
    this.date,
    this.title,
    this.breadCrumb,
    this.transactionType,
    this.customCategory,
    this.customCategoryPath,
    this.item,
  });

  factory Requests.fromJson(Map<String, dynamic> json) {
    return Requests(
      name: json['name'],
      owner: json['owner'],
      creation: json['creation'],
      modified: json['modified'],
      modifiedBy: json['modified_by'],
      docstatus: json['docstatus'],
      parent: json['parent'],
      parentfield: json['parentfield'],
      parenttype: json['parenttype'],
      idx: json['idx'],
      status: json['status'],
      client: json['client'],
      subject: json['subject'],
      description: json['description'],
      raisedBy: json['raised_by'],
      namingSeries: json['naming_series'],
      serviceType: json['service_type'],
      service: json['service'],
      date: json['date'],
      title: json['title'],
      breadCrumb: json['bread_crumb'],
      transactionType: json['transaction_type'],
      customCategory: json['custom_category'],
      customCategoryPath: json['custom_category_path'],
      item: json['item'],
    );
  }
}
