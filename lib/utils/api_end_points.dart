class ApiEndpoints {
  static const String baseUrl = "https://quantilab.online/api";
  // "https://quantilab.cloud/api";
  // "https://springgreen-oryx-905284.hostingersite.com/api";

  static String login() => "$baseUrl/auditor_login";

  static String getAppointmentsWithCategories() =>
      "$baseUrl/getAuditorAppointmentsWithCat";

  static String getAppointments() => "$baseUrl/getAuditorAppointments";

  static String getCategories(int checklistId, int appointmentId) =>
      "$baseUrl/getChecklistCategoryByID/$checklistId/$appointmentId";

  static String getReportCategories() => "$baseUrl/getReportCategory";

  static String submitReportCategories() => "$baseUrl/submitAuditTestResponses";

  static String getSampleCategoriesReports(int appointmentId) =>
      "$baseUrl/getAudiTestResponses?appointment_id=$appointmentId";

  static String submitCompleteAuditUrl() => "$baseUrl/completeAuditAppointment";

  static String getSubCategories(int categoryId, int appointmentId) =>
      "$baseUrl/getChecklistSubCategoryByID/$categoryId/$appointmentId";

  static String getFaqs(int subCategoryId, int appointmentId) =>
      "$baseUrl/getChecklistSubCategoryQuestionaryByID/$subCategoryId/$appointmentId";

  static String getAnswers(int subCategoryId, int appointmentId) =>
      "$baseUrl/getChecklistSubCategoryQuestionaryByID/$subCategoryId/$appointmentId";

  static String getCompletedAnswers(String options, int appointmentId) =>
      "$baseUrl/getAuditResponseByStatus/$appointmentId/$options";

  static String submitAnswers() => "$baseUrl/submitAuditResponses";

  /// CORRECTIVE ACTION API'S
  static String getAuditorNcAppointments() =>
      "$baseUrl/getAuditorNcAppointments";

  static String getChecklistNcCategories(int checkListId, int appointmentId) =>
      "$baseUrl/getChecklistNcCategoryByID/$checkListId/$appointmentId";

  static String getChecklistNcSubCategories(
          int checkListCategoryId, int appointmentId) =>
      "$baseUrl/getChecklistNcSubCategoryByID/$checkListCategoryId/$appointmentId";

  static String getChecklistNcQuestionary(
          int checkListSubCategoryId, int appointmentId) =>
      "$baseUrl/getChecklistNcSubCategoryQuestionaryByID/$checkListSubCategoryId/$appointmentId";

  static String submitNCAuditResponses() => "$baseUrl/submitNCAuditResponses";

  static String reviewNCAuditResponses() => "$baseUrl/reviewNCAuditResponses";
}
