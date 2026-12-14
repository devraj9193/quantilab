class GetAnswersModel {
  bool? status;
  String? message;
  Data? data;

  GetAnswersModel({this.status, this.message, this.data});

  GetAnswersModel.fromJson(Map<String, dynamic> json) {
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
  List<Answers>? subcategoriesQuestions;

  Data({this.subcategoriesQuestions});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['subcategoriesQuestions'] != null) {
      subcategoriesQuestions = <Answers>[];
      json['subcategoriesQuestions'].forEach((v) {
        subcategoriesQuestions!.add(Answers.fromJson(v));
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

class Answers {
  int? id;
  int? checklistSubCategoryId;
  String? question;
  String? tpp;
  int? questionTypeId;
  String? questionTypeName;
  String? status;
  Response? response;

  Answers(
      {this.id,
        this.checklistSubCategoryId,
        this.question,
        this.tpp,
        this.questionTypeId,
        this.questionTypeName,
        this.status,
        this.response});

  Answers.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    checklistSubCategoryId = json['checklist_sub_category_id'];
    question = json['question'].toString();
    tpp = json['tpp'].toString();
    questionTypeId = json['question_type_id'];
    questionTypeName = json['question_type_name'].toString();
    status = json['status'].toString();
    response = json['response'] != null
        ? Response.fromJson(json['response'])
        : null;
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
    if (response != null) {
      data['response'] = response!.toJson();
    }
    return data;
  }
}

class Response {
  String? answer;
  String? comment;
  String? file;  // full URL or null
  String? tpp;
  String? earnedPoints;
  String? status;

  Response({
    this.answer,
    this.comment,
    this.file,
    this.tpp,
    this.earnedPoints,
    this.status,
  });

  Response.fromJson(Map<String, dynamic> json) {
    answer = json['answer']?.toString();
    comment = json['comment']?.toString();

    final rawFile = json['file']?.toString() ?? '';
    final uri = Uri.tryParse(rawFile);
    if (uri != null && (rawFile.contains('/storage/uploads/') || rawFile.endsWith('.jpg') || rawFile.endsWith('.png'))) {
      file = rawFile;
    } else {
      file = null;
    }

    tpp = json['tpp']?.toString();
    earnedPoints = json['earned_points']?.toString();
    status = json['status']?.toString();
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


// class Response {
//   String? answer;
//   String? comment;
//   String? file;
//   String? tpp;
//   String? earnedPoints;
//   String? status;
//
//   Response(
//       {this.answer,
//         this.comment,
//         this.file,
//         this.tpp,
//         this.earnedPoints,
//         this.status});
//
//   Response.fromJson(Map<String, dynamic> json) {
//     answer = json['answer'].toString();
//     comment = json['comment'].toString();
//     file = json['file'].toString();
//     tpp = json['tpp'].toString();
//     earnedPoints = json['earned_points'].toString();
//     status = json['status'].toString();
//   }
//
//   Map<String, dynamic> toJson() {
//     final Map<String, dynamic> data = <String, dynamic>{};
//     data['answer'] = answer;
//     data['comment'] = comment;
//     data['file'] = file;
//     data['tpp'] = tpp;
//     data['earned_points'] = earnedPoints;
//     data['status'] = status;
//     return data;
//   }
// }
