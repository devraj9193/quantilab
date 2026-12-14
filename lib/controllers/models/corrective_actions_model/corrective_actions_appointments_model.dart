class CorrectiveActionsAppointmentsModel {
  bool? status;
  String? message;
  Data? data;

  CorrectiveActionsAppointmentsModel({this.status, this.message, this.data});

  CorrectiveActionsAppointmentsModel.fromJson(Map<String, dynamic> json) {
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
  List<NcAppointments>? ncAppointments;
  List<NcAppointments>? ncAppointmentsCrossed;

  Data({this.ncAppointments, this.ncAppointmentsCrossed});

  Data.fromJson(Map<String, dynamic> json) {
    if (json['nc_appointments'] != null) {
      ncAppointments = <NcAppointments>[];
      json['nc_appointments'].forEach((v) {
        ncAppointments!.add(NcAppointments.fromJson(v));
      });
    }
    if (json['nc_appointments_crossed'] != null) {
      ncAppointmentsCrossed = <NcAppointments>[];
      json['nc_appointments_crossed'].forEach((v) {
        ncAppointmentsCrossed!.add(NcAppointments.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (ncAppointments != null) {
      data['nc_appointments'] =
          ncAppointments!.map((v) => v.toJson()).toList();
    }
    if (ncAppointmentsCrossed != null) {
      data['nc_appointments_crossed'] =
          ncAppointmentsCrossed!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class NcAppointments {
  int? id;
  String? date;
  String? ncSubmissionDeadline;
  String? auditorId;
  String? auditorName;
  String? auditDuration;
  String? checklist;
  int? checklistId;
  String? withSample;
  String? status;
  String? report;
  String? totalAuditSum;
  String? auditAverage;
  String? weightageScore;
  String? sampleScore;
  String? overallScore;
  String? additionalScore;
  String? aptType;
  int? clientId;
  Client? client;
  NcProgress? ncProgress;

  NcAppointments(
      {this.id,
        this.date,
        this.ncSubmissionDeadline,
        this.auditorId,
        this.auditorName,
        this.auditDuration,
        this.checklist,
        this.checklistId,
        this.withSample,
        this.status,
        this.report,
        this.totalAuditSum,
        this.auditAverage,
        this.weightageScore,
        this.sampleScore,
        this.overallScore,
        this.additionalScore,
        this.aptType,
        this.clientId,
        this.client,
        this.ncProgress});

  NcAppointments.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    date = json['date'].toString();
    ncSubmissionDeadline = json['nc_submission_deadline'].toString();
    auditorId = json['auditor_id'].toString();
    auditorName = json['auditor_name'].toString();
    auditDuration = json['audit_duration'].toString();
    checklist = json['checklist'].toString();
    checklistId = json['checklist_id'];
    withSample = json['with_sample'].toString();
    status = json['status'].toString();
    report = json['report'].toString();
    totalAuditSum = json['total_audit_sum'].toString();
    auditAverage = json['audit_average'].toString();
    weightageScore = json['weightage_score'].toString();
    sampleScore = json['sample_score'].toString();
    overallScore = json['overall_score'].toString();
    additionalScore = json['additional_score'].toString();
    aptType = json['apt_type'].toString();
    clientId = json['client_id'];
    client =
    json['client'] != null ? Client.fromJson(json['client']) : null;
    ncProgress = json['nc_progress'] != null
        ? NcProgress.fromJson(json['nc_progress'])
        : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['date'] = date;
    data['nc_submission_deadline'] = ncSubmissionDeadline;
    data['auditor_id'] = auditorId;
    data['auditor_name'] = auditorName;
    data['audit_duration'] = auditDuration;
    data['checklist'] = checklist;
    data['checklist_id'] = checklistId;
    data['with_sample'] = withSample;
    data['status'] = status;
    data['report'] = report;
    data['total_audit_sum'] = totalAuditSum;
    data['audit_average'] = auditAverage;
    data['weightage_score'] = weightageScore;
    data['sample_score'] = sampleScore;
    data['overall_score'] = overallScore;
    data['additional_score'] = additionalScore;
    data['apt_type'] = aptType;
    data['client_id'] = clientId;
    if (client != null) {
      data['client'] = client!.toJson();
    }
    if (ncProgress != null) {
      data['nc_progress'] = ncProgress!.toJson();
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
  int? complyingTypeId;
  String? contactPerson;
  String? contactCountryCode;
  String? contactNumber;
  String? banner;
  String? logo;

  Client(
      {this.userId,
        this.name,
        this.email,
        this.clientCode,
        this.registrationNumber,
        this.address,
        this.pincode,
        this.complyingTypeId,
        this.contactPerson,
        this.contactCountryCode,
        this.contactNumber,
        this.banner,
        this.logo});

  Client.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    name = json['name'].toString();
    email = json['email'].toString();
    clientCode = json['client_code'].toString();
    registrationNumber = json['registration_number'].toString();
    address = json['address'].toString();
    pincode = json['pincode'].toString();
    complyingTypeId = json['complying_type_id'];
    contactPerson = json['contact_person'].toString();
    contactCountryCode = json['contact_country_code'].toString();
    contactNumber = json['contact_number'].toString();
    banner = json['banner'].toString();
    logo = json['logo'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    data['name'] = name;
    data['email'] = email;
    data['client_code'] = clientCode;
    data['registration_number'] = registrationNumber;
    data['address'] = address;
    data['pincode'] = pincode;
    data['complying_type_id'] = complyingTypeId;
    data['contact_person'] = contactPerson;
    data['contact_country_code'] = contactCountryCode;
    data['contact_number'] = contactNumber;
    data['banner'] = banner;
    data['logo'] = logo;
    return data;
  }
}

class NcProgress {
  String? approved;
  String? pending;
  String? rejected;
  String? notSubmitted;

  NcProgress({this.approved, this.pending, this.rejected, this.notSubmitted});

  NcProgress.fromJson(Map<String, dynamic> json) {
    approved = json['approved'].toString();
    pending = json['pending'].toString();
    rejected = json['rejected'].toString();
    notSubmitted = json['not_submitted'].toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['approved'] = approved;
    data['pending'] = pending;
    data['rejected'] = rejected;
    data['not_submitted'] = notSubmitted;
    return data;
  }
}
