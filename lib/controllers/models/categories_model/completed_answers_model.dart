class CompletedAnswersModel {
  bool? success;
  String? appointmentId;
  String? answer;
  List<CompletedAnswers>? data;

  CompletedAnswersModel(
      {this.success, this.appointmentId, this.answer, this.data});

  CompletedAnswersModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    appointmentId = json['appointment_id'].toString();
    answer = json['answer'].toString();
    if (json['data'] != null) {
      data = <CompletedAnswers>[];
      json['data'].forEach((v) {
        data!.add(CompletedAnswers.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['appointment_id'] = appointmentId;
    data['answer'] = answer;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CompletedAnswers {
  int? categoryId;
  String? categoryName;
  List<CompletedSubcategories>? subcategories;

  CompletedAnswers({this.categoryId, this.categoryName, this.subcategories});

  CompletedAnswers.fromJson(Map<String, dynamic> json) {
    categoryId = json['category_id'];
    categoryName = json['category_name'].toString();
    if (json['subcategories'] != null) {
      subcategories = <CompletedSubcategories>[];
      json['subcategories'].forEach((v) {
        subcategories!.add(CompletedSubcategories.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['category_id'] = categoryId;
    data['category_name'] = categoryName;
    if (subcategories != null) {
      data['subcategories'] =
          subcategories!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CompletedSubcategories {
  int? subcategoryId;
  String? subcategoryName;
  List<CompletedQuestions>? questions;

  CompletedSubcategories({this.subcategoryId, this.subcategoryName, this.questions});

  CompletedSubcategories.fromJson(Map<String, dynamic> json) {
    subcategoryId = json['subcategory_id'];
    subcategoryName = json['subcategory_name'].toString();
    if (json['questions'] != null) {
      questions = <CompletedQuestions>[];
      json['questions'].forEach((v) {
        questions!.add(CompletedQuestions.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['subcategory_id'] = subcategoryId;
    data['subcategory_name'] = subcategoryName;
    if (questions != null) {
      data['questions'] = questions!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class CompletedQuestions {
  int? questionId;
  String? question;
  String? answer;
  String? comment;
  String? file;

  CompletedQuestions({this.questionId, this.question, this.answer,this.comment,this.file});

  CompletedQuestions.fromJson(Map<String, dynamic> json) {
    questionId = json['question_id'];
    question = json['question'].toString();
    answer = json['answer'].toString();
    comment = json['comment'].toString();
    file = json['file'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['question_id'] = questionId;
    data['question'] = question;
    data['answer'] = answer;
    data['comment'] = comment;
    data['file'] = file;
    return data;
  }
}
