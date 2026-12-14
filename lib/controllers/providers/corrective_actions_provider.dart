import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../utils/api_end_points.dart';
import '../../utils/app_config.dart';
import '../../utils/network_service.dart';
import '../models/corrective_actions_model/corrective_actions_appointments_model.dart';
import '../models/corrective_actions_model/corrective_actions_categories_model.dart';
import '../models/corrective_actions_model/corrective_actions_questions_model.dart';
import '../models/corrective_actions_model/corrective_actions_sub_categories_model.dart';

enum LoadingType {
  appointments,
  category,
  subCategory,
  questions,
  submitCA,
  reviewCA,
}

class CorrectiveActionsProvider extends ChangeNotifier {
  /// ================= LOADING STATE =================

  final Set<LoadingType> _loadingTypes = {};

  bool isLoading(LoadingType type) {
    return _loadingTypes.contains(type);
  }

  void setLoading(LoadingType type, bool value) {
    if (value) {
      _loadingTypes.add(type);
    } else {
      _loadingTypes.remove(type);
    }

    notifyListeners();
  }

  /// ================= ERROR =================

  void handleError(BuildContext context, Object error) {
    if (!context.mounted) return;

    AppConfig().showSnackBar(
      context,
      "Error: $error",
      isError: true,
    );
  }

  /// =================================================
  /// APPOINTMENTS
  /// =================================================

  List<NcAppointments> pending = [];
  List<NcAppointments> completed = [];

  Future<void> fetchAppointments(
    BuildContext context,
  ) async {
    setLoading(
      LoadingType.appointments,
      true,
    );

    try {
      final data = await NetworkService.get(
        ApiEndpoints.getAuditorNcAppointments(),
      );

      if (data["status"] == true) {
        final model = CorrectiveActionsAppointmentsModel.fromJson(data);

        pending = model.data?.ncAppointments ?? [];

        completed = model.data?.ncAppointmentsCrossed ?? [];

        notifyListeners();
      } else {
        handleError(
          context,
          data["message"] ?? "Unable to fetch appointments",
        );
      }
    } catch (e) {
      handleError(context, e);
    } finally {
      setLoading(
        LoadingType.appointments,
        false,
      );
    }
  }

  /// =================================================
  /// CATEGORIES
  /// =================================================

  List<Categories> categories = [];

  Future<void> fetchCategories(
    BuildContext context,
    int checkListId,
    int appointmentId,
  ) async {
    setLoading(
      LoadingType.category,
      true,
    );

    try {
      final data = await NetworkService.get(
        ApiEndpoints.getChecklistNcCategories(
          checkListId,
          appointmentId,
        ),
      );

      if (data["status"] == true) {
        final model = CorrectiveActionsCategoriesModel.fromJson(data);

        categories = model.data?.categories ?? [];

        notifyListeners();
      } else {
        handleError(
          context,
          data["message"] ?? "Unable to fetch categories",
        );
      }
    } catch (e) {
      handleError(context, e);
    } finally {
      setLoading(
        LoadingType.category,
        false,
      );
    }
  }

  /// =================================================
  /// SUB CATEGORIES
  /// =================================================

  List<Subcategories> subCategories = [];

  Future<void> fetchSubCategories(
    BuildContext context,
    int checkListCategoryId,
    int appointmentId,
  ) async {
    setLoading(
      LoadingType.subCategory,
      true,
    );

    try {
      final data = await NetworkService.get(
        ApiEndpoints.getChecklistNcSubCategories(
          checkListCategoryId,
          appointmentId,
        ),
      );

      if (data["status"] == true) {
        final model = CorrectiveActionsSubCategoriesModel.fromJson(data);

        subCategories = model.data?.subcategories ?? [];

        notifyListeners();
      } else {
        handleError(
          context,
          data["message"] ?? "Unable to fetch sub categories",
        );
      }
    } catch (e) {
      handleError(context, e);
    } finally {
      setLoading(
        LoadingType.subCategory,
        false,
      );
    }
  }

  /// =================================================
  /// QUESTIONS
  /// =================================================

  List<SubcategoriesQuestions> questions = [];

  Future<void> fetchQuestions(
    BuildContext context,
    int checkListSubCategoryId,
    int appointmentId,
  ) async {
    setLoading(
      LoadingType.questions,
      true,
    );

    try {
      final data = await NetworkService.get(
        ApiEndpoints.getChecklistNcQuestionary(
          checkListSubCategoryId,
          appointmentId,
        ),
      );

      if (data["status"] == true) {
        final model = CorrectiveActionsQuestionsModel.fromJson(data);

        questions = model.data?.subcategoriesQuestions ?? [];

        notifyListeners();
      } else {
        handleError(
          context,
          data["message"] ?? "Unable to fetch questions",
        );
      }
    } catch (e) {
      handleError(context, e);
    } finally {
      setLoading(
        LoadingType.questions,
        false,
      );
    }
  }

  /// =================================================
  /// SUBMIT NC AUDIT RESPONSE
  /// CLIENT / SUPERVISOR
  /// =================================================

  Future<bool> submitNCAuditResponse({
    required BuildContext context,
    required int appointmentId,
    required int checklistCategoryId,
    required int checklistSubCategoryId,
    required int questionId,
    required String comment,
    XFile? file,
  }) async {
    setLoading(LoadingType.submitCA, true);

    try {
      final data = await NetworkService.postMultipart(
        ApiEndpoints.submitNCAuditResponses(),
        {
          'appointment_id': appointmentId.toString(),
          'checklist_category_id': checklistCategoryId.toString(),
          'checklist_sub_category_id': checklistSubCategoryId.toString(),
          'question_id': questionId.toString(),
          'comment': comment,
        },
        file: file,
        fileFieldName: 'file',
      );

      if (data["status"] == true) {
        // Refresh questions after successful submit
        await fetchQuestions(context, checklistSubCategoryId, appointmentId);

        if (context.mounted) {
          AppConfig().showSnackBar(
            context,
            data["message"] ?? "Corrective action submitted successfully",
          );
        }

        return true;
      }

      handleError(
          context, data["message"] ?? "Unable to submit corrective action");

      return false;
    } catch (e) {
      handleError(context, e);
      return false;
    } finally {
      setLoading(LoadingType.submitCA, false);
    }
  }

  /// =================================================
  /// REVIEW NC AUDIT RESPONSE
  /// AUDITOR / ADMIN
  /// =================================================
  Future<bool> reviewNCAuditResponse({
    required BuildContext context,
    required int submissionId,
    required String status,
    required String auditComment,
    required int appointmentId,
    required int refreshSubCategoryId,
  }) async {
    setLoading(LoadingType.reviewCA, true);

    try {
      final data = await NetworkService.post(
        ApiEndpoints.reviewNCAuditResponses(),
        {
          'submission_id': submissionId,
          'status': status,
          'audit_comment': auditComment,
        },
      );

      debugPrint("Review NC Response: $data");

      if (data["status"] == true) {
        await fetchQuestions(context, refreshSubCategoryId, appointmentId);

        if (context.mounted) {
          AppConfig().showSnackBar(
              context, data["message"] ?? "Response reviewed successfully");
        }

        return true;
      }

      // Handles 422 API response
      if (context.mounted) {
        AppConfig().showSnackBar(
            context, data["message"] ?? "Unable to review response",
            isError: true);
      }

      return false;
    } catch (e) {
      if (context.mounted) {
        AppConfig().showSnackBar(context, e.toString(), isError: true);
      }

      return false;
    } finally {
      setLoading(LoadingType.reviewCA, false);
    }
  }
}
