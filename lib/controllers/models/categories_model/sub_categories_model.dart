class SubCategoriesModel {
  bool? status;
  String? message;
  Data? data;

  SubCategoriesModel({this.status, this.message, this.data});

  SubCategoriesModel.fromJson(Map<String, dynamic> json) {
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
  List<SubCategories>? subcategories;

  Data({this.subcategories});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['subcategories'] != null) {
      subcategories = <SubCategories>[];
      json['subcategories'].forEach((v) {
        subcategories!.add(SubCategories.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (subcategories != null) {
      data['subcategories'] = subcategories!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SubCategories {
  int? id;
  int? checklistCategoryId;
  String? name;
  String? weightage;
  String? file;
  String? status;
  String? orderSeq;
  String? createdAt;
  String? updatedAt;
  String? totalPossiblePoints;
  String? totalEarnedPoints;
  String? isCompleted;

  SubCategories({
    this.id,
    this.checklistCategoryId,
    this.name,
    this.weightage,
    this.file,
    this.status,
    this.orderSeq,
    this.createdAt,
    this.updatedAt,
    this.totalPossiblePoints,
    this.totalEarnedPoints,
    this.isCompleted,
  });

  SubCategories.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    checklistCategoryId = json['checklist_category_id'];
    name = json['name'].toString();
    weightage = json['weightage'].toString();
    file = json['file'].toString();
    status = json['status'].toString();
    orderSeq = json['order_seq'].toString();
    createdAt = json['created_at'].toString();
    updatedAt = json['updated_at'].toString();
    totalPossiblePoints = json['total_possible_points'].toString();
    totalEarnedPoints = json['total_earned_points'].toString();
    isCompleted = json['is_completed'].toString();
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
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    data['total_possible_points'] = totalPossiblePoints;
    data['total_earned_points'] = totalEarnedPoints;
    data['is_completed'] = isCompleted;
    return data;
  }
}

// class SubCategoriesModel {
//   bool? success;
//   List<SubCategories>? data;
//
//   SubCategoriesModel({
//      this.success,
//      this.data,
//   });
//
//   factory SubCategoriesModel.fromJson(Map<String, dynamic> json) => SubCategoriesModel(
//     success: json["success"],
//     data: List<SubCategories>.from(json["data"].map((x) => SubCategories.fromJson(x))),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "success": success,
//     "data": List<dynamic>.from(data!.map((x) => x.toJson())),
//   };
// }
//
// class SubCategories {
//   int? id;
//   int? checklistCategoryId;
//   String? name;
//   String? weightage;
//   String? file;
//   String? status;
//   int? orderSeq;
//   DateTime? createdAt;
//   DateTime? updatedAt;
//
//   SubCategories({
//      this.id,
//      this.checklistCategoryId,
//      this.name,
//      this.weightage,
//      this.file,
//      this.status,
//      this.orderSeq,
//      this.createdAt,
//      this.updatedAt,
//   });
//
//   factory SubCategories.fromJson(Map<String, dynamic> json) => SubCategories(
//     id: json["id"],
//     checklistCategoryId: json["checklist_category_id"],
//     name: json["name"].toString(),
//     weightage: json["weightage"].toString(),
//     file: json["file"].toString(),
//     status: json["status"].toString(),
//     orderSeq: json["order_seq"],
//     createdAt: DateTime.parse(json["created_at"]),
//     updatedAt: DateTime.parse(json["updated_at"]),
//   );
//
//   Map<String, dynamic> toJson() => {
//     "id": id,
//     "checklist_category_id": checklistCategoryId,
//     "name": name,
//     "weightage": weightage,
//     "file": file,
//     "status": status,
//     "order_seq": orderSeq,
//     "created_at": createdAt?.toIso8601String(),
//     "updated_at": updatedAt?.toIso8601String(),
//   };
// }
