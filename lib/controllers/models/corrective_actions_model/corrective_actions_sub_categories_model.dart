import 'corrective_actions_appointments_model.dart';

class CorrectiveActionsSubCategoriesModel {
  bool? status;
  String? message;
  Data? data;

  CorrectiveActionsSubCategoriesModel({this.status, this.message, this.data});

  CorrectiveActionsSubCategoriesModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    message = json['message'].toString();
    data = json['data'] != null ? Data.fromJson(json['data']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['message'] = message;
    if (this.data != null) {
      data['data'] = this.data!.toJson();
    }
    return data;
  }
}

class Data {
  List<Subcategories>? subcategories;

  Data({this.subcategories});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['subcategories'] != null) {
      subcategories = <Subcategories>[];
      json['subcategories'].forEach((v) {
        subcategories!.add(Subcategories.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (subcategories != null) {
      data['subcategories'] =
          subcategories!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Subcategories {
  int? id;
  int? checklistCategoryId;
  String? name;
  String? weightage;
  String? file;
  String? status;
  String? orderSeq;
  NcProgress? ncProgress;

  Subcategories(
      {this.id,
      this.checklistCategoryId,
      this.name,
      this.weightage,
      this.file,
      this.status,
      this.orderSeq,
      this.ncProgress});

  Subcategories.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    checklistCategoryId = json['checklist_category_id'];
    name = json['name'].toString();
    weightage = json['weightage'].toString();
    file = json['file'].toString();
    status = json['status'].toString();
    orderSeq = json['order_seq'].toString();
    ncProgress = json['nc_progress'] != null
        ? NcProgress.fromJson(json['nc_progress'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['checklist_category_id'] = checklistCategoryId;
    data['name'] = name;
    data['weightage'] = weightage;
    data['file'] = file;
    data['status'] = status;
    data['order_seq'] = orderSeq;
    if (ncProgress != null) {
      data['nc_progress'] = ncProgress!.toJson();
    }
    return data;
  }
}