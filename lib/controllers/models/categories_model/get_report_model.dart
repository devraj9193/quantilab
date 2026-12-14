class GetReportCategoryModel {
  bool? status;
  List<Report>? data;

  GetReportCategoryModel({this.status, this.data});

  GetReportCategoryModel.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    if (json['data'] != null) {
      data = <Report>[];
      json['data'].forEach((v) {
        data!.add(Report.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Report {
  int? id;
  String? name;

  Report({this.id, this.name});

  Report.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    return data;
  }
}
