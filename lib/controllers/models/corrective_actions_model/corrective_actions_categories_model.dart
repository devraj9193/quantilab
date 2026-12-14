import 'corrective_actions_appointments_model.dart';

class CorrectiveActionsCategoriesModel {
  bool? status;
  String? message;
  Data? data;

  CorrectiveActionsCategoriesModel({this.status, this.message, this.data});

  CorrectiveActionsCategoriesModel.fromJson(Map<String, dynamic> json) {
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
  List<Categories>? categories;

  Data({this.categories});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['categories'] != null) {
      categories = <Categories>[];
      json['categories'].forEach((v) {
        categories!.add(Categories.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (categories != null) {
      data['categories'] = categories!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Categories {
  int? id;
  int? checklistId;
  String? name;
  String? file;
  String? status;
  NcProgress? ncProgress;

  Categories(
      {this.id,
        this.checklistId,
        this.name,
        this.file,
        this.status,
        this.ncProgress});

  Categories.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    checklistId = json['checklist_id'];
    name = json['name'].toString();
    file = json['file'].toString();
    status = json['status'].toString();
    ncProgress = json['nc_progress'] != null
        ? NcProgress.fromJson(json['nc_progress'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['checklist_id'] = checklistId;
    data['name'] = name;
    data['file'] = file;
    data['status'] = status;
    if (ncProgress != null) {
      data['nc_progress'] = ncProgress!.toJson();
    }
    return data;
  }
}