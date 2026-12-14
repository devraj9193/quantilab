class CorrectiveActionsQuestionsModel {
  bool? status;
  String? message;
  Data? data;

  CorrectiveActionsQuestionsModel({this.status, this.message, this.data});

  CorrectiveActionsQuestionsModel.fromJson(Map<String, dynamic> json) {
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
  List<SubcategoriesQuestions>? subcategoriesQuestions;

  Data({this.subcategoriesQuestions});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['subcategoriesQuestions'] != null) {
      subcategoriesQuestions = <SubcategoriesQuestions>[];
      json['subcategoriesQuestions'].forEach((v) {
        subcategoriesQuestions!.add(SubcategoriesQuestions.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (subcategoriesQuestions != null) {
      data['subcategoriesQuestions'] =
          subcategoriesQuestions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SubcategoriesQuestions {
  int? id;
  int? checklistSubCategoryId;
  String? question;
  String? tpp;
  int? questionTypeId;
  String? questionTypeName;
  String? status;
  String? weightage;
  String? ncStatus;
  AuditResponse? auditResponse;
  List<NcSubmissions>? ncSubmissions;

  SubcategoriesQuestions(
      {this.id,
        this.checklistSubCategoryId,
        this.question,
        this.tpp,
        this.questionTypeId,
        this.questionTypeName,
        this.status,
        this.weightage,
        this.ncStatus,
        this.auditResponse,
        this.ncSubmissions});

  SubcategoriesQuestions.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    checklistSubCategoryId = json['checklist_sub_category_id'];
    question = json['question'].toString();
    tpp = json['tpp'].toString();
    questionTypeId = json['question_type_id'];
    questionTypeName = json['question_type_name'].toString();
    status = json['status'].toString();
    weightage = json['weightage '].toString();
    ncStatus = json['nc_status'].toString();
    auditResponse = json['audit_response'] != null
        ? AuditResponse.fromJson(json['audit_response'])
        : null;
    if (json['nc_submissions'] != null) {
      ncSubmissions = <NcSubmissions>[];
      json['nc_submissions'].forEach((v) {
        ncSubmissions!.add(NcSubmissions.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['checklist_sub_category_id'] = checklistSubCategoryId;
    data['question'] = question;
    data['tpp'] = tpp;
    data['question_type_id'] = questionTypeId;
    data['question_type_name'] = questionTypeName;
    data['status'] = status;
    data['weightage '] = weightage;
    data['nc_status'] = ncStatus;
    if (auditResponse != null) {
      data['audit_response'] = auditResponse!.toJson();
    }
    if (ncSubmissions != null) {
      data['nc_submissions'] =
          ncSubmissions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class AuditResponse {
  String? answer;
  String? comment;
  String? file;
  String? tpp;
  String? earnedPoints;
  String? status;

  AuditResponse(
      {this.answer,
        this.comment,
        this.file,
        this.tpp,
        this.earnedPoints,
        this.status});

  AuditResponse.fromJson(Map<String, dynamic> json) {
    answer = json['answer'].toString();
    comment = json['comment'].toString();
    file = json['file'].toString();
    tpp = json['tpp'].toString();
    earnedPoints = json['earned_points'].toString();
    status = json['status'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['answer'] = answer;
    data['comment'] = comment;
    data['file'] = file;
    data['tpp'] = tpp;
    data['earned_points'] = earnedPoints;
    data['status'] = status;
    return data;
  }
}

class NcSubmissions {
  int? id;
  String? status;
  String? comment;
  String? file;
  String? submittedBy;
  String? submittedAt;
  String? auditComment;
  String? reviewedBy;
  String? reviewedAt;

  NcSubmissions(
      {this.id,
        this.status,
        this.comment,
        this.file,
        this.submittedBy,
        this.submittedAt,
        this.auditComment,
        this.reviewedBy,
        this.reviewedAt});

  NcSubmissions.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    status = json['status'].toString();
    comment = json['comment'].toString();
    file = json['file'].toString();
    submittedBy = json['submitted_by'].toString();
    submittedAt = json['submitted_at'].toString();
    auditComment = json['audit_comment'].toString();
    reviewedBy = json['reviewed_by'].toString();
    reviewedAt = json['reviewed_at'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['status'] = status;
    data['comment'] = comment;
    data['file'] = file;
    data['submitted_by'] = submittedBy;
    data['submitted_at'] = submittedAt;
    data['audit_comment'] = auditComment;
    data['reviewed_by'] = reviewedBy;
    data['reviewed_at'] = reviewedAt;
    return data;
  }
}
