class GetAppointmentsModel {
  bool? status;
  String? message;
  Data? data;

  GetAppointmentsModel({this.status, this.message, this.data});

  GetAppointmentsModel.fromJson(Map<String, dynamic> json) {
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
  List<Ongoing>? upcoming;
  List<Ongoing>? ongoing;
  List<Ongoing>? completed;

  Data({this.upcoming, this.ongoing, this.completed});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['upcoming'] != null) {
      upcoming = <Ongoing>[];
      json['upcoming'].forEach((v) {
        upcoming!.add(Ongoing.fromJson(v));
      });
    }
    if (json['ongoing'] != null) {
      ongoing = <Ongoing>[];
      json['ongoing'].forEach((v) {
        ongoing!.add(Ongoing.fromJson(v));
      });
    }
    if (json['completed'] != null) {
      completed = <Ongoing>[];
      json['completed'].forEach((v) {
        completed!.add(Ongoing.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (upcoming != null) {
      data['upcoming'] = upcoming!.map((v) => v.toJson()).toList();
    }
    if (ongoing != null) {
      data['ongoing'] = ongoing!.map((v) => v.toJson()).toList();
    }
    if (completed != null) {
      data['completed'] = completed!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Ongoing {
  int? id;
  String? date;
  String? auditorId;
  String? auditorName;
  String? auditDuration;
  String? checklist;
  int? checklistId;
  String? status;
  String? report;
  String? totalAuditSum;
  String? auditAverage;
  String? weightageScore;
  String? sampleScore;
  String? overallScore;
  String? withSample;
  String? aptType;
  String? clientId;
  Client? client;

  Ongoing(
      {this.id,
      this.date,
      this.auditorId,
      this.auditorName,
      this.auditDuration,
      this.checklist,
      this.checklistId,
      this.status,
      this.report,
      this.totalAuditSum,
      this.auditAverage,
      this.weightageScore,
      this.sampleScore,
      this.overallScore,
      this.withSample,
      this.aptType,
      this.clientId,
      this.client});

  Ongoing.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    date = json['date'].toString();
    auditorId = json['auditor_id'].toString();
    auditorName = json['auditor_name'].toString();
    auditDuration = json['audit_duration'].toString();
    checklist = json['checklist'].toString();
    checklistId = json['checklist_id'];
    status = json['status'].toString();
    report = json['report'].toString();
    totalAuditSum = json['total_audit_sum'].toString();
    auditAverage = json['audit_average'].toString();
    weightageScore = json['weightage_score'].toString();
    sampleScore = json['sample_score'].toString();
    overallScore = json['overall_score'].toString();
    withSample = json['with_sample'].toString();
    aptType = json['apt_type'].toString();
    clientId = json['client_id'].toString();
    client = json['client'] != null ? Client.fromJson(json['client']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['date'] = date;
    data['auditor_id'] = auditorId;
    data['auditor_name'] = auditorName;
    data['audit_duration'] = auditDuration;
    data['checklist'] = checklist;
    data['checklist_id'] = checklistId;
    data['status'] = status;
    data['report'] = report;
    data['total_audit_sum'] = totalAuditSum;
    data['audit_average'] = auditAverage;
    data['weightage_score'] = weightageScore;
    data['sample_score'] = sampleScore;
    data['overall_score'] = overallScore;
    data['with_sample'] = withSample;
    data['apt_type'] = aptType;
    data['client_id'] = clientId;
    if (client != null) {
      data['client'] = client!.toJson();
    }
    return data;
  }
}

class Client {
  int? userId;
  String? name;
  String? email;
  String? clientCode;
  String? registrationNumber;
  String? address;
  String? pincode;
  String? complyingTypeId;
  String? contactPerson;
  String? contactCountryCode;
  String? contactNumber;
  String? banner;
  String? logo;

  Client({
    this.userId,
    this.name,
    this.email,
    this.clientCode,
    this.registrationNumber,
    this.address,
    this.pincode,this.complyingTypeId,
    this.contactPerson,
    this.contactCountryCode,
    this.contactNumber,
    this.banner,
    this.logo,
  });

  Client.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    name = json['name'].toString();
    email = json['email'].toString();
    clientCode = json['client_code'];
    registrationNumber = json['registration_number'];
    address = json['address'];
    pincode = json['pincode'];complyingTypeId = json['complying_type_id'].toString();
    contactPerson = json['contact_person'];
    contactCountryCode = json['contact_country_code'];
    contactNumber = json['contact_number'];
    banner = json['banner'];
    logo = json['logo'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    data['name'] = name;
    data['email'] = email;
    data['client_code'] = clientCode;
    data['registration_number'] = registrationNumber;
    data['address'] = address;
    data['pincode'] = pincode;data['complying_type_id'] =complyingTypeId;
    data['contact_person'] = contactPerson;
    data['contact_country_code'] = contactCountryCode;
    data['contact_number'] = contactNumber;
    data['banner'] = banner;
    data['logo'] = logo;
    return data;
  }
}
