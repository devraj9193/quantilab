class GetSampleReportsModel {
  bool? status;
  String? message;
  Data? data;

  GetSampleReportsModel({this.status, this.message, this.data});

  GetSampleReportsModel.fromJson(Map<String, dynamic> json) {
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
  List<SampleReports>? reports;

  Data({this.reports});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['reports'] != null) {
      reports = <SampleReports>[];
      json['reports'].forEach((v) {
        reports!.add(SampleReports.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (reports != null) {
      data['reports'] = reports!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SampleReports {
  int? id;
  int? appointmentId;
  int? categoryId;
  String? categoryName;
  String? name;
  String? reportNo;
  String? result;
  String? comments;
  String? actualScore;
  String? targetScore;
  String? report;

  SampleReports(
      {this.id,
      this.appointmentId,
      this.categoryId,
      this.categoryName,
      this.name,
      this.reportNo,
      this.result,
      this.comments,
      this.actualScore,
      this.targetScore,
      this.report});

  SampleReports.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    appointmentId = json['appointment_id'];
    categoryId = json['category_id'];
    categoryName = json['category_name'].toString();
    name = json['name'].toString();
    reportNo = json['report_no'].toString();
    result = json['result'].toString();
    comments = json['comments'].toString();
    actualScore = json['actual_score'].toString();
    targetScore = json['target_score'].toString();
    report = json['report'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['appointment_id'] = appointmentId;
    data['category_id'] = categoryId;
    data['category_name'] = categoryName;
    data['name'] = name;
    data['report_no'] = reportNo;
    data['result'] = result;
    data['comments'] = comments;
    data['actual_score'] = actualScore;
    data['target_score'] = targetScore;
    data['report'] = report;
    return data;
  }
}
