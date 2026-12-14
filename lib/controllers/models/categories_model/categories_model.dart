class CategoriesModel {
  bool? status;
  String? message;
  Data? data;

  CategoriesModel({this.status, this.message, this.data});

  CategoriesModel.fromJson(Map<String, dynamic> json) {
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
  String? createdAt;
  String? updatedAt;
  String? totalPossiblePoints;
  String? totalEarnedPoints;
  String? totalPercentage;
  String? isCompleted;

  Categories({
    this.id,
    this.checklistId,
    this.name,
    this.file,
    this.status,
    this.createdAt,
    this.updatedAt,
    this.totalPossiblePoints,
    this.totalEarnedPoints,
    this.totalPercentage,
    this.isCompleted,
  });

  Categories.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    checklistId = json['checklist_id'];
    name = json['name'].toString();
    file = json['file'].toString();
    status = json['status'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    totalPossiblePoints = json['total_possible_points'].toString();
    totalEarnedPoints = json['total_earned_points'].toString();
    totalPercentage = json['total_percentage'].toString();
    isCompleted = json['is_completed'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['checklist_id'] = checklistId;
    data['name'] = name;
    data['file'] = file;
    data['status'] = status;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['total_possible_points'] = totalPossiblePoints;
    data['total_earned_points'] = totalEarnedPoints;
    data['total_percentage'] = totalPercentage;
    data['is_completed'] = isCompleted;
    return data;
  }
}

// class CategoriesModel {
//   bool? success;
//   String? message;
//   List<Categories>? data;
//
//   CategoriesModel({
//      this.success,
//     this.message,
//      this.data,
//   });
//
//   factory CategoriesModel.fromJson(Map<String, dynamic> json) => CategoriesModel(
//     success: json["success"],
//     message: json['message'].toString(),
//     data: List<Categories>.from(json["data"].map((x) => Categories.fromJson(x))),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "success": success,
//     'message':message,
//     "data": List<dynamic>.from(data!.map((x) => x.toJson())),
//   };
// }
//
// class Categories {
//   int? id;
//   int? checklistId;
//   String? name;
//   String? file;
//   String? status;
//   String? createdAt;
//   String? updatedAt;
//
//   Categories({
//      this.id,
//      this.checklistId,
//      this.name,
//      this.file,
//      this.status,
//      this.createdAt,
//      this.updatedAt,
//   });
//
//   factory Categories.fromJson(Map<String, dynamic> json) => Categories(
//     id: json["id"],
//     checklistId: json["checklist_id"],
//     name: json["name"].toString(),
//     file: json["file"].toString(),
//     status: json["status"].toString(),
//     createdAt: json["created_at"].toString(),
//     updatedAt: json["updated_at"].toString(),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "id": id,
//     "checklist_id": checklistId,
//     "name": name,
//     "file": file,
//     "status": status,
//     "created_at": createdAt,
//     "updated_at": updatedAt,
//   };
// }
