import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb; // to detect web
import 'package:hive/hive.dart';
import 'dart:typed_data';
import 'dart:html' as html;
import 'package:http/http.dart' as http;

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:quantilab_web/utils/navigation_helper.dart';
import '../../dashboard_screen.dart';
import '../../screens/my_appointment_screens/categories_screens/faq_screen.dart';
import '../../screens/my_appointment_screens/categories_screens/sub_categories_screen.dart';
import '../../utils/api_end_points.dart';
import '../../utils/app_config.dart';
import '../../utils/internet_checker.dart';
import '../../utils/network_service.dart';
import '../models/auth_models/login_model.dart';
import '../models/categories_model/categories_model.dart';
import '../models/categories_model/completed_answers_model.dart';
import '../models/categories_model/get_answers_model.dart';
import '../models/categories_model/get_appointments_model.dart';
import '../models/categories_model/get_report_model.dart';
import '../models/categories_model/get_sample_reports_model.dart';
import '../models/categories_model/questions_model.dart';
import '../models/categories_model/send_ans_success_model.dart';
import '../models/categories_model/sub_categories_model.dart';
import '../models/error_model.dart';

enum LoadingType {
  appointments,
  categories,
  getReports,
  submitReports,
  getSample,
  sub,
  faq,
  faqSubmit,
  getAns,
  completeAudit,
}

class SampleItem {
  TextEditingController textController;
  String? selectedOption;

  SampleItem({String? value, this.selectedOption})
      : textController = TextEditingController(text: value);

  Map<String, dynamic> toJson() => {
        "value": textController.text,
        "type": selectedOption ?? "",
      };
}

class CategoriesProvider extends ChangeNotifier {
  final pref = AppConfig().preferences;

  bool isLoading = false;
  bool reportsLoading = false;
  bool submitReports = false;
  bool getSampleReportsLoading = false;
  bool isAppointmentsLoading = false;
  bool isSubCatLoading = false;
  bool isFaqLoading = false;
  bool isSubmitting = false;
  bool isAnswersLoading = false;
  bool isComplete = false;

  /// store all categories, sub categories and questions api response
  final box = Hive.box("auditBox");

  List<Categories> categories = [];
  List<Categories> filteredCategories = [];

  List<Report> getReports = [];
  List<SampleItem> items = [];

  List<SampleReports> getSampleReportsList = [];

  List<SubCategories> subCategories = [];
  List<Questions> faqs = [];
  List<Ongoing> upcoming = [];
  List<Ongoing> ongoing = [];
  List<Ongoing> completed = [];
  List<Answers> answers = [];

  Future<void> getAppointments(BuildContext context) async {
    _setLoading(true, type: LoadingType.appointments);

    final isOnline = await NetworkUtils.isOnline();

    try {
      if (isOnline) {
        // ✅ Hit API
        final data = await NetworkService.get(
          ApiEndpoints.getAppointmentsWithCategories(),
        );

        if (data['status'] == true) {
          final model = GetAppointmentsModel.fromJson(data);

          upcoming = model.data?.upcoming ?? [];
          ongoing = model.data?.ongoing ?? [];
          completed = model.data?.completed ?? [];

          // ✅ Save to local storage (cache)
          await pref?.setString('appointments_cache', jsonEncode(data));

          debugPrint("✅ Appointments fetched from API and cached");
        } else {
          final error = ErrorModel.fromJson(data);
          AppConfig().showSnackBar(
            context,
            error.message ?? 'Something went wrong',
            isError: true,
          );
        }
      } else {
        // ✅ Load from cache (offline)
        final cachedData = pref?.getString('appointments_cache');

        if (cachedData != null) {
          final data = jsonDecode(cachedData);
          final model = GetAppointmentsModel.fromJson(data);

          upcoming = model.data?.upcoming ?? [];
          ongoing = model.data?.ongoing ?? [];
          completed = model.data?.completed ?? [];

          debugPrint("📴 Loaded appointments from cache (offline)");
        } else {
          debugPrint("⚠️ No cached data available offline");
          AppConfig().showSnackBar(
            context,
            "No cached data available. Please connect to the internet once.",
            isError: true,
          );
        }
      }
    } catch (e) {
      debugPrint("❌ Error fetching appointments: $e");
    }

    _setLoading(false, type: LoadingType.appointments);
  }

  Future<void> fetchAppointments(BuildContext context,
      {bool fromSave = false}) async {
    _setLoading(true, type: LoadingType.appointments);

    try {
      // 🔹 Online fetch
      final data = await NetworkService.get(ApiEndpoints.getAppointments());

      if (data['status'] == true) {
        final model = GetAppointmentsModel.fromJson(data);

        upcoming = model.data?.upcoming ?? [];
        ongoing = model.data?.ongoing ?? [];
        completed = model.data?.completed ?? [];

        debugPrint("Appointments (online): ${model.data}");

        // ✅ Only save if triggered from Save button
        if (fromSave) {
          await box.put("appointments", model.toJson());
        }
      } else {
        final error = ErrorModel.fromJson(data);
        AppConfig().showSnackBar(
          context,
          error.message ?? 'Something went wrong',
          isError: true,
        );
      }
    } catch (e) {
      debugPrint("API error → Fallback to Hive cache");

      final cached = box.get("appointments");

      if (cached != null) {
        try {
          // ✅ Deep convert every nested map/list into Map<String, dynamic>
          Map<String, dynamic> deepConvert(Map input) {
            return input.map((key, value) {
              if (value is Map) {
                return MapEntry(key.toString(), deepConvert(value));
              } else if (value is List) {
                return MapEntry(
                  key.toString(),
                  value.map((e) => e is Map ? deepConvert(e) : e).toList(),
                );
              } else {
                return MapEntry(key.toString(), value);
              }
            });
          }

          final parsed = deepConvert(cached);

          final model = GetAppointmentsModel.fromJson(parsed);

          upcoming = model.data?.upcoming ?? [];
          ongoing = model.data?.ongoing ?? [];
          completed = model.data?.completed ?? [];

          debugPrint("Appointments (offline): ${model.data}");
        } catch (e) {
          debugPrint("Hive cache parsing error: $e");
        }
      }
    }

    _setLoading(false, type: LoadingType.appointments);
  }

  Future<void> fetchCategories(
    BuildContext context,
    int checklistId,
    int appointmentId, {
    bool fromSave = false,
  }) async {
    _setLoading(true, type: LoadingType.categories);

    try {
      final data = await NetworkService.get(
          ApiEndpoints.getCategories(checklistId, appointmentId));

      if (data['status'] == true) {
        final model = CategoriesModel.fromJson(data);
        categories = model.data?.categories ?? [];
        filteredCategories = List.from(categories);

        // ✅ Save when triggered manually
        if (fromSave) {
          await box.put("categories_${checklistId}_$appointmentId",
              categories.map((e) => e.toJson()).toList());
        }

        debugPrint("✅ Categories (online): ${categories.length}");
      } else {
        final error = ErrorModel.fromJson(data);
        AppConfig().showSnackBar(
            context, error.message ?? 'Something went wrong',
            isError: true);
      }
    } catch (e) {
      debugPrint("⚠️ API error → Fallback to Hive cache (Categories)");

      final cached = box.get("categories_${checklistId}_$appointmentId");
      if (cached != null) {
        try {
          // ✅ Force cast cached list into List<Map<String, dynamic>>
          final cachedList = (cached as List)
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();

          final model = CategoriesModel.fromJson({
            "data": {"categories": cachedList}
          });

          categories = model.data?.categories ?? [];
          filteredCategories = List.from(categories);

          debugPrint("📦 Categories (offline): ${categories.length}");
        } catch (e) {
          debugPrint("Hive cache parsing error Categories: $e");
        }
      }
    }

    _setLoading(false, type: LoadingType.categories);
  }

  Future<void> fetchSubCategories(
    BuildContext context,
    int categoryId,
    int appointmentId, {
    bool fromSave = false,
  }) async {
    _setLoading(true, type: LoadingType.sub);

    try {
      final data = await NetworkService.get(
          ApiEndpoints.getSubCategories(categoryId, appointmentId));

      if (data['status'] == true) {
        final model = SubCategoriesModel.fromJson(data);
        subCategories = model.data?.subcategories ?? [];

        if (fromSave) {
          await box.put("subcats_${categoryId}_$appointmentId",
              subCategories.map((e) => e.toJson()).toList());
        }

        debugPrint("✅ SubCategories (online): ${subCategories.length}");
      } else {
        final error = ErrorModel.fromJson(data);
        AppConfig().showSnackBar(
            context, error.message ?? 'Something went wrong',
            isError: true);
      }
    } catch (e) {
      debugPrint("⚠️ API error → Fallback to Hive cache (SubCategories)");

      final cached = box.get("subcats_${categoryId}_$appointmentId");
      if (cached != null) {
        try {
          // ✅ Cast the cached list to List<Map<String, dynamic>>
          final List<Map<String, dynamic>> cachedList =
              List<Map<dynamic, dynamic>>.from(cached)
                  .map((e) => Map<String, dynamic>.from(e))
                  .toList();

          final model = SubCategoriesModel.fromJson({
            "data": {"subcategories": cachedList}
          });
          subCategories = model.data?.subcategories ?? [];

          debugPrint("📦 SubCategories (offline): ${subCategories.length}");
        } catch (e) {
          debugPrint("Hive cache parsing error SubCategories: $e");
        }
      }
    }

    _setLoading(false, type: LoadingType.sub);
  }

  Future<List<Answers>> fetchAnswers(
    BuildContext context,
    int subCategoryId,
    int appointmentId, {
    bool fromSave = false,
  }) async {
    _setLoading(true, type: LoadingType.faq);

    List<Answers> result = [];

    try {
      final data = await NetworkService.get(
        ApiEndpoints.getAnswers(subCategoryId, appointmentId),
      );

      if (data['status'] == true) {
        final model = GetAnswersModel.fromJson(data);

        result = model.data?.subcategoriesQuestions ?? [];

        if (fromSave) {
          await box.put(
            "answers_${subCategoryId}_$appointmentId",
            result.map((e) => e.toJson()).toList(),
          );
        }

        debugPrint(
          "Answers for $subCategoryId: ${result.length}",
        );
      } else {
        final error = ErrorModel.fromJson(data);

        if (context.mounted) {
          AppConfig().showSnackBar(
            context,
            error.message ?? 'Something went wrong',
            isError: true,
          );
        }
      }
    } catch (e) {
      debugPrint("API error → Fallback to Hive cache: $e");

      final cached = box.get(
        "answers_${subCategoryId}_$appointmentId",
      );

      if (cached != null) {
        try {
          final cachedList = (cached as List).map((item) {
            return _deepCast(item);
          }).toList();

          final model = GetAnswersModel.fromJson({
            "data": {
              "subcategoriesQuestions": cachedList,
            }
          });

          result = model.data?.subcategoriesQuestions ?? [];
        } catch (e) {
          debugPrint("Hive cache parsing error: $e");
        }
      }
    }

    // Keep existing provider data for compatibility.
    answers = result;

    notifyListeners();

    _setLoading(false, type: LoadingType.faq);

    return result;
  }

  // Future<void> fetchAnswers(
  //   BuildContext context,
  //   int subCategoryId,
  //   int appointmentId, {
  //   bool fromSave = false,
  // }) async {
  //   _setLoading(true, type: LoadingType.faq);
  //
  //   // ✅ Clear old answers before fresh API call
  //   answers = [];
  //   notifyListeners();
  //
  //   try {
  //     // ✅ Try API first
  //     final data = await NetworkService.get(
  //       ApiEndpoints.getAnswers(subCategoryId, appointmentId),
  //     );
  //
  //     if (data['status'] == true) {
  //       final model = GetAnswersModel.fromJson(data);
  //       answers = model.data?.subcategoriesQuestions ?? [];
  //
  //       if (fromSave) {
  //         await box.put(
  //           "answers_${subCategoryId}_$appointmentId",
  //           answers.map((e) => e.toJson()).toList(),
  //         );
  //       }
  //
  //       debugPrint("✅ Answers (online): ${answers.length}");
  //     } else {
  //       final error = ErrorModel.fromJson(data);
  //       AppConfig().showSnackBar(
  //         context,
  //         error.message ?? 'Something went wrong',
  //         isError: true,
  //       );
  //     }
  //   } catch (e) {
  //     debugPrint("⚠️ API error → Fallback to Hive cache (Answers)");
  //
  //     final cached = box.get("answers_${subCategoryId}_$appointmentId");
  //     if (cached != null) {
  //       try {
  //         List<Map<String, dynamic>> cachedList = (cached as List).map((item) {
  //           return _deepCast(item);
  //         }).toList();
  //
  //         final model = GetAnswersModel.fromJson({
  //           "data": {"subcategoriesQuestions": cachedList}
  //         });
  //
  //         answers = model.data?.subcategoriesQuestions ?? [];
  //         debugPrint("📦 Answers (offline): ${answers.length}");
  //       } catch (e) {
  //         debugPrint("Hive cache parsing error Answers: $e");
  //       }
  //     }
  //   }
  //
  //   notifyListeners();
  //   _setLoading(false, type: LoadingType.faq);
  // }

  Map<String, dynamic> _deepCast(Map input) {
    return input.map((key, value) {
      if (value is Map) {
        return MapEntry(key.toString(), _deepCast(value));
      } else if (value is List) {
        return MapEntry(
          key.toString(),
          value.map((e) => e is Map ? _deepCast(e) : e).toList(),
        );
      } else {
        return MapEntry(key.toString(), value);
      }
    });
  }

  bool isChecklistSaved(int appointmentId) {
    final hasCategories = box.keys.any((key) =>
        key.toString().startsWith("categories_") &&
        key.toString().endsWith("_$appointmentId"));
    final hasSubcats = box.keys.any((key) =>
        key.toString().startsWith("subcats_") &&
        key.toString().endsWith("_$appointmentId"));
    final hasAnswers = box.keys.any((key) =>
        key.toString().startsWith("answers_") &&
        key.toString().endsWith("_$appointmentId"));

    return hasCategories && hasSubcats && hasAnswers;
  }

  Future<void> clearAuditCache(int appointmentId) async {
    try {
      // 🔹 Delete all categories for this appointment
      final categoryKeys = box.keys
          .where((key) =>
              key.toString().startsWith("categories_") &&
              key.toString().endsWith("_$appointmentId"))
          .toList();
      for (var key in categoryKeys) {
        await box.delete(key);
      }

      // 🔹 Delete all subcategories for this appointment
      final subcatKeys = box.keys
          .where((key) =>
              key.toString().startsWith("subcats_") &&
              key.toString().endsWith("_$appointmentId"))
          .toList();
      for (var key in subcatKeys) {
        await box.delete(key);
      }

      // 🔹 Delete all answers for this appointment
      final answerKeys = box.keys
          .where((key) =>
              key.toString().startsWith("answers_") &&
              key.toString().endsWith("_$appointmentId"))
          .toList();
      for (var key in answerKeys) {
        await box.delete(key);
      }

      debugPrint(
          "🗑 Cleared cache for appointmentId $appointmentId (categories, subcategories, answers)");
    } catch (e) {
      debugPrint("❌ Error while clearing cache: $e");
    }
  }

  void setCategories(List<Categories> list) {
    categories = list;
    filteredCategories = List.from(list);
    notifyListeners();
  }

  // Future<void> fetchAppointments() async {
  //   _setLoading(true, type: LoadingType.appointments);
  //
  //   try {
  //     final data = await NetworkService.get(ApiEndpoints.getAppointments());
  //     final model = GetAppointmentsModel.fromJson(data);
  //     upcoming = model.data?.upcoming ?? [];
  //     ongoing = model.data?.ongoing ?? [];
  //     completed = model.data?.completed ?? [];
  //     debugPrint("Appointments : ${model.data}");
  //   } catch (e) {
  //     debugPrint("Error: $e");
  //   }
  //
  //   _setLoading(false, type: LoadingType.appointments);
  // }
  //
  // Future<void> fetchCategories(int checklistId, int appointmentId) async {
  //   _setLoading(true, type: LoadingType.categories);
  //
  //   try {
  //     final data = await NetworkService.get(
  //         ApiEndpoints.getCategories(checklistId, appointmentId));
  //     final model = CategoriesModel.fromJson(data);
  //     categories = model.data?.categories ?? [];
  //     filteredCategories = List.from(categories); // Initial copy
  //     debugPrint("Categories : $categories");
  //   } catch (e) {
  //     debugPrint("Error: $e");
  //   }
  //
  //   _setLoading(false, type: LoadingType.categories);
  // }
  //
  // Future<void> fetchSubCategories(int categoryId, int appointmentId) async {
  //   _setLoading(true, type: LoadingType.sub);
  //
  //   try {
  //     final data = await NetworkService.get(
  //         ApiEndpoints.getSubCategories(categoryId, appointmentId));
  //     final model = SubCategoriesModel.fromJson(data);
  //     subCategories = model.data?.subcategories ?? [];
  //   } catch (e) {
  //     debugPrint("Error: $e");
  //   }
  //
  //   _setLoading(false, type: LoadingType.sub);
  // }
  //
  // Future<void> fetchAnswers(int subCategoryId, int appointmentId) async {
  //   _setLoading(true, type: LoadingType.faq);
  //
  //   try {
  //     final data = await NetworkService.get(
  //         ApiEndpoints.getAnswers(subCategoryId, appointmentId));
  //     final model = GetAnswersModel.fromJson(data);
  //     answers = model.data?.subcategoriesQuestions ?? [];
  //   } catch (e) {
  //     debugPrint("Error: $e");
  //   }
  //   _setLoading(false, type: LoadingType.faq);
  // }

  void searchCategories(String query) {
    if (query.trim().isEmpty) {
      filteredCategories = List.from(categories);
    } else {
      final q = query.toLowerCase();
      filteredCategories = categories
          .where((cat) => (cat.name ?? '').toLowerCase().contains(q))
          .toList();
    }
    notifyListeners();
  }

  void clearSearch() {
    filteredCategories = List.from(categories);
    notifyListeners();
  }

  Future<void> fetchReportCategories() async {
    _setLoading(true, type: LoadingType.getReports);

    try {
      final data = await NetworkService.get(ApiEndpoints.getReportCategories());
      final model = GetReportCategoryModel.fromJson(data);
      getReports = model.data ?? [];
      debugPrint("getReports : $getReports");
    } catch (e) {
      debugPrint("Error: $e");
    }

    _setLoading(false, type: LoadingType.getReports);
  }

  /// ➕ Add Sample Row
  void addSampleRow() {
    items.add(SampleItem());
    notifyListeners();
  }

  /// ➖ Remove Sample Row
  void removeSampleRow(int index) {
    if (items.length > 1) {
      items.removeAt(index);
      notifyListeners();
    }
  }

  /// 🔁 Update Item
  void updateItem(int index, String value, String selectedOption) {
    items[index].textController.text = value;
    items[index].selectedOption = selectedOption;
    notifyListeners();
  }

  void clearSamples() {
    items.clear();
    notifyListeners();
  }

  /// ✅ Format for API Submission
  List<Map<String, dynamic>> toJson() {
    final Map<String, List<String>> grouped = {};

    for (var item in items) {
      final id = item.selectedOption;
      String name = item.textController.text.trim();

      if (id != null && name.isNotEmpty) {
        // ✅ Remove commas and extra spaces from input
        name = name.replaceAll(",", "").trim();

        if (name.isNotEmpty) {
          if (!grouped.containsKey(id)) {
            grouped[id] = [];
          }
          grouped[id]!.add(name);
        }
      }
    }

    return grouped.entries.map((e) {
      return {
        "category_id": int.parse(e.key),
        "names": e.value,
      };
    }).toList();
  }

  Future<void> submitReportsData(
    BuildContext context,
    Map<String, dynamic> data,
  ) async {
    _setLoading(true, type: LoadingType.submitReports);

    try {
      final response = await NetworkService.post(
        ApiEndpoints.submitReportCategories(), // replace with actual endpoint
        data,
      );

      final model =
          SendAnsSuccessModel.fromJson(response); // 👈 use response directly
      if (model.status == true) {
        AppConfig().showSnackBar(context, model.message ?? '', isError: false);
        Navigator.pop(context);
      } else {
        debugPrint('Error response: ${response.body}');
        AppConfig().showSnackBar(context, response.body, isError: true);
      }
    } catch (e) {
      debugPrint('❌ Submission failed: $e');
      AppConfig().showSnackBar(
        context,
        'Submission failed. Please try again.',
        isError: true,
      );
    } finally {
      _setLoading(false, type: LoadingType.submitReports);
    }
  }

  Future<void> fetchSampleReports(int appointmentId) async {
    _setLoading(true, type: LoadingType.getSample);

    try {
      final data = await NetworkService.get(
          ApiEndpoints.getSampleCategoriesReports(appointmentId));
      final model = GetSampleReportsModel.fromJson(data);
      getSampleReportsList = model.data?.reports ?? [];
      debugPrint("getSampleReportsList : $getSampleReportsList");
    } catch (e) {
      debugPrint("Error: $e");
    }

    _setLoading(false, type: LoadingType.getSample);
  }

  Future<void> submitCompleteAudit(
      BuildContext context, Map<String, dynamic> data,
      {required int tapIndex}) async {
    _setLoading(true, type: LoadingType.completeAudit);

    try {
      final response = await NetworkService.post(
        ApiEndpoints.submitCompleteAuditUrl(), // replace with actual endpoint
        data,
      );

      final model =
          SendAnsSuccessModel.fromJson(response); // 👈 use response directly
      if (model.status == true) {
        AppConfig().showSnackBar(context, model.message ?? '', isError: false);
        NavigationHelper.push(
          context,
          DashboardScreen(initialIndex: 0, tapIndex: tapIndex),
        );
      } else {
        debugPrint('Error response: ${response.body}');
        AppConfig().showSnackBar(context, response.body, isError: true);
      }
    } catch (e) {
      debugPrint('❌ Submission failed: $e');
      AppConfig().showSnackBar(
        context,
        'Submission failed. Please try again.',
        isError: true,
      );
    } finally {
      _setLoading(false, type: LoadingType.completeAudit);
    }
  }

  Future<void> fetchFaqs(int subCategoryId, int appointmentId) async {
    _setLoading(true, type: LoadingType.faq);

    try {
      final data = await NetworkService.get(
          ApiEndpoints.getFaqs(subCategoryId, appointmentId));
      final model = QuestionsModel.fromJson(data);
      faqs = model.data?.subcategoriesQuestions ?? [];
    } catch (e) {
      debugPrint("Error: $e");
    }
    _setLoading(false, type: LoadingType.faq);
  }

  // Future<http.MultipartFile?> _toMultipartFile({
  //   required dynamic fileValue,
  //   required String fieldName,
  //   required int i,
  //   required int j,
  // }) async {
  //   try {
  //     if (fileValue == null || (fileValue is String && fileValue.isEmpty)) {
  //       return null;
  //     }
  //
  //     // Base64 string
  //     if (fileValue is String &&
  //         (fileValue.startsWith('/9j/') ||
  //             fileValue.startsWith('data:image'))) {
  //       final base64Str =
  //           fileValue.contains(',') ? fileValue.split(',').last : fileValue;
  //       Uint8List bytes = base64Decode(base64Str);
  //       return http.MultipartFile.fromBytes(
  //         fieldName,
  //         bytes,
  //         filename: 'image_${i}_$j.jpg',
  //       );
  //     }
  //
  //     if (kIsWeb) {
  //       // Uint8List already in memory
  //       if (fileValue is Uint8List) {
  //         return http.MultipartFile.fromBytes(
  //           fieldName,
  //           fileValue,
  //           filename: 'upload_${i}_$j.jpg',
  //         );
  //       }
  //
  //       // html.File from file picker
  //       if (fileValue is html.File) {
  //         final reader = html.FileReader();
  //         reader.readAsArrayBuffer(fileValue);
  //         await reader.onLoad.first;
  //         final bytes = Uint8List.view(reader.result as ByteBuffer);
  //
  //         if (bytes.isEmpty) return null; // avoid empty files
  //
  //         return http.MultipartFile.fromBytes(
  //           fieldName,
  //           bytes,
  //           filename: fileValue.name,
  //         );
  //       }
  //
  //       debugPrint("⚠️ Unsupported file type for web: $fileValue");
  //       return null;
  //     } else {
  //       // Mobile local file path
  //       if (fileValue is String) {
  //         final file = File(fileValue);
  //         if (await file.exists()) {
  //           final bytes = await file.readAsBytes();
  //           final filename = file.path.split(Platform.pathSeparator).last;
  //           return http.MultipartFile.fromBytes(
  //             fieldName,
  //             bytes,
  //             filename: filename,
  //           );
  //         }
  //       }
  //     }
  //   } catch (e) {
  //     debugPrint("❌ File processing failed: $e");
  //   }
  //   return null;
  // }

  Future<http.MultipartFile?> _toMultipartFile({
    required dynamic fileValue,
    required String fieldName,
    required int i,
    required int j,
  }) async {
    try {
      if (fileValue is Uint8List) {
        if (fileValue.isEmpty) return null;

        return http.MultipartFile.fromBytes(
          fieldName,
          fileValue,
          filename: 'question_${i}_$j.jpg',
        );
      }

      if (fileValue is String && fileValue.isNotEmpty) {
        // Existing server URL is not a new upload.
        // It will be passed as a normal multipart text field.
        return null;
      }
    } catch (e) {
      debugPrint("File conversion error: $e");
      rethrow;
    }

    return null;
  }

  Future<bool> submitAnswers(
    BuildContext context,
    Map<String, dynamic> data,
    List<AnsweredQuestion> answeredQuestions, {
    required Categories category,
    required Ongoing appointment,
    required bool isUpcoming,
    required int tapIndex,
    UserDetails? userDetails,
  }) async {
    if (isSubmitting) return false;

    _setLoading(true, type: LoadingType.faqSubmit);

    try {
      final uri = Uri.parse(ApiEndpoints.submitAnswers());
      final request = http.MultipartRequest('POST', uri);

      final token = NetworkService.getHeaderToken();

      if (token != null) {
        request.headers['Authorization'] = token;
      }

      request.fields['appointment_id'] = data['appointment_id'].toString();

      request.fields['client_id'] = data['client_id'].toString();

      request.fields['auditor_id'] = data['auditor_id'].toString();

      final submissions = data['submissions'] as List<dynamic>;

      for (int i = 0; i < submissions.length; i++) {
        final submission = submissions[i] as Map<String, dynamic>;

        request.fields['submissions[$i][checklist_category_id]'] =
            submission['checklist_category_id'].toString();

        request.fields['submissions[$i][checklist_sub_category_id]'] =
            submission['checklist_sub_category_id'].toString();

        request.fields['submissions[$i][weightage]'] =
            submission['weightage'].toString();

        final responses = submission['responses'] as List<dynamic>;

        for (int j = 0; j < responses.length; j++) {
          final response = responses[j] as Map<String, dynamic>;

          final fileKey = 'submissions[$i][responses][$j][file]';

          for (final entry in response.entries) {
            if (entry.key == 'file') continue;

            request.fields['submissions[$i][responses][$j][${entry.key}]'] =
                entry.value?.toString() ?? '';
          }

          final fileValue = response['file'];

          // if (fileValue is Uint8List) {
          //   // New image bytes
          //   if (fileValue.isEmpty) {
          //     throw Exception('Empty image for response $j');
          //   }
          //
          //   request.files.add(
          //     http.MultipartFile.fromBytes(
          //       fileKey,
          //       fileValue,
          //       filename: 'question_${i}_$j.jpg',
          //     ),
          //   );
          //
          //   debugPrint('NEW IMAGE UPLOADED: $fileKey');
          // } else if (fileValue is String &&
          //     fileValue.startsWith('data:image/')) {
          //   // Base64 image (new image or existing image converted from URL)
          //   final commaIndex = fileValue.indexOf(',');
          //
          //   if (commaIndex == -1) {
          //     throw Exception('Invalid Base64 image for response $j');
          //   }
          //
          //   final mimeType = fileValue.substring(5, fileValue.indexOf(';'));
          //   final extension = mimeType.split('/').last == 'jpeg'
          //       ? 'jpg'
          //       : mimeType.split('/').last;
          //
          //   final bytes = base64Decode(fileValue.substring(commaIndex + 1));
          //
          //   if (bytes.isEmpty) {
          //     throw Exception('Decoded image is empty for response $j');
          //   }
          //
          //   request.files.add(
          //     http.MultipartFile.fromBytes(
          //       fileKey,
          //       bytes,
          //       filename: 'question_${i}_$j.$extension',
          //     ),
          //   );
          //
          //   debugPrint('BASE64 IMAGE UPLOADED: $fileKey');
          // } else if (fileValue is String && fileValue.startsWith('http')) {
          //   request.fields[fileKey] = fileValue;
          //   debugPrint('EXISTING IMAGE URL: $fileKey');
          // } else {
          //   request.fields[fileKey] = '';
          // }

          if (fileValue is Uint8List) {
            if (fileValue.isEmpty) {
              throw Exception('Empty upload for response $j');
            }

            final multipartFile = http.MultipartFile.fromBytes(
              fileKey,
              fileValue,
              filename: 'question_${i}_$j.jpg',
            );

            request.files.add(multipartFile);

            debugPrint(
              'NEW FILE: $fileKey | ${fileValue.length} bytes',
            );
          } else if (fileValue is String &&
              fileValue.isNotEmpty) {
            // Preserve existing uploaded server file.
            request.fields[fileKey] = fileValue;

            debugPrint('EXISTING FILE: $fileKey');
          } else {
            request.fields[fileKey] = '';
          }
        }
      }

      debugPrint('========== SUBMIT REQUEST ==========');
      debugPrint('URL: ${request.url}');
      debugPrint('Fields: ${request.fields.length}');
      debugPrint('Files: ${request.files.length}');
      debugPrint('====================================');

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(
        streamedResponse,
      );

      debugPrint('========== SUBMIT RESPONSE ==========');
      debugPrint('Status: ${response.statusCode}');
      debugPrint('Body: ${response.body}');
      debugPrint('=====================================');

      Map<String, dynamic> result;

      try {
        final decoded = jsonDecode(response.body);

        if (decoded is! Map) {
          throw const FormatException('Invalid response format');
        }

        result = Map<String, dynamic>.from(decoded);
      } catch (e) {
        debugPrint('Response parsing error: $e');

        if (context.mounted) {
          AppConfig().showSnackBar(
            context,
            'Invalid server response (${response.statusCode})',
            isError: true,
          );
        }

        return false;
      }

      final bool isSuccess =
          (response.statusCode == 200 || response.statusCode == 201) &&
              result['status'] == true;

      final String message = result['message']?.toString() ??
          (isSuccess
              ? 'Checklist submitted successfully'
              : 'Checklist submission failed');

      if (context.mounted) {
        AppConfig().showSnackBar(
          context,
          message,
          isError: !isSuccess,
        );
      }

      if (isSuccess) {
        debugPrint('✅ SUBMISSION SUCCESS');
        return true;
      }

      debugPrint('❌ SUBMISSION FAILED: $message');
      return false;
    } catch (e, stackTrace) {
      debugPrint('SUBMIT API ERROR: $e');
      debugPrint('$stackTrace');

      if (context.mounted) {
        AppConfig().showSnackBar(
          context,
          'Submission failed. Please try again.',
          isError: true,
        );
      }

      return false;
    } finally {
      _setLoading(false, type: LoadingType.faqSubmit);
    }
  }

  // Future<void> submitAnswers(
  //   BuildContext context,
  //   Map<String, dynamic> data,
  //   List<AnsweredQuestion> answeredQuestions, {
  //   required Categories category,
  //   required Ongoing appointment,
  //   required bool isUpcoming,
  //   required int tapIndex,
  //   UserDetails? userDetails,
  // }) async {
  //   _setLoading(true, type: LoadingType.faqSubmit);
  //
  //   try {
  //     final uri = Uri.parse(ApiEndpoints.submitAnswers());
  //     final request = http.MultipartRequest('POST', uri);
  //
  //     // Auth token
  //     final token = NetworkService.getHeaderToken();
  //     if (token != null) {
  //       request.headers['Authorization'] = token;
  //     }
  //
  //     // Common fields
  //     request.fields['appointment_id'] = data['appointment_id'].toString();
  //     request.fields['client_id'] = data['client_id'].toString();
  //     request.fields['auditor_id'] = data['auditor_id'].toString();
  //
  //     final submissions = data['submissions'] as List<dynamic>;
  //
  //     for (int i = 0; i < submissions.length; i++) {
  //       final submission = submissions[i] as Map<String, dynamic>;
  //
  //       request.fields['submissions[$i][checklist_category_id]'] =
  //           submission['checklist_category_id'].toString();
  //       request.fields['submissions[$i][checklist_sub_category_id]'] =
  //           submission['checklist_sub_category_id'].toString();
  //       request.fields['submissions[$i][weightage]'] =
  //           submission['weightage'].toString();
  //
  //       final responses = submission['responses'] as List<dynamic>;
  //
  //       for (int j = 0; j < responses.length; j++) {
  //         final response = responses[j] as Map<String, dynamic>;
  //
  //         final fileKey =
  //             'submissions[$i][responses][$j][file]';
  //
  //         for (final entry in response.entries) {
  //           if (entry.key == 'file') continue;
  //
  //           request.fields[
  //           'submissions[$i][responses][$j][${entry.key}]'
  //           ] = entry.value?.toString() ?? '';
  //         }
  //
  //         final fileValue = response['file'];
  //
  //         if (fileValue is Uint8List) {
  //           final multipartFile = await _toMultipartFile(
  //             fileValue: fileValue,
  //             fieldName: fileKey,
  //             i: i,
  //             j: j,
  //           );
  //
  //           if (multipartFile != null) {
  //             request.files.add(multipartFile);
  //
  //             debugPrint(
  //               "📎 NEW FILE: $fileKey "
  //                   "(${multipartFile.length} bytes)",
  //             );
  //           }
  //         } else if (fileValue is String &&
  //             fileValue.isNotEmpty) {
  //           // Preserve existing uploaded file reference.
  //           request.fields[fileKey] = fileValue;
  //
  //           debugPrint("📎 EXISTING FILE PRESERVED: $fileKey");
  //         } else {
  //           request.fields[fileKey] = '';
  //         }
  //       }
  //     }
  //
  //     // Send request
  //     final streamedResponse = await request.send();
  //     final response = await http.Response.fromStream(streamedResponse);
  //
  //     debugPrint('📡 Status Code: ${response.statusCode}');
  //     debugPrint('📡 Raw Response: ${response.body}');
  //
  //     if (response.statusCode == 201) {
  //       try {
  //         final result = jsonDecode(response.body);
  //         final model = SendAnsSuccessModel.fromJson(result);
  //
  //         if (model.status == true) {
  //           AppConfig()
  //               .showSnackBar(context, model.message ?? '', isError: false);
  //
  //           Navigator.push(
  //             context,
  //             MaterialPageRoute(
  //               builder: (context) => SubCategoriesScreen(
  //                 category: category,
  //                 appointment: appointment,
  //                 isUpcoming: isUpcoming,
  //                 tapIndex: tapIndex,
  //                 userDetails: userDetails,
  //               ),
  //             ),
  //           );
  //         } else {
  //           AppConfig().showSnackBar(
  //             context,
  //             model.message ?? 'Unknown error',
  //             isError: true,
  //           );
  //         }
  //       } catch (e) {
  //         debugPrint('❌ JSON parse failed: $e');
  //         AppConfig().showSnackBar(
  //           context,
  //           'Invalid server response',
  //           isError: true,
  //         );
  //       }
  //     } else {
  //       AppConfig().showSnackBar(
  //         context,
  //         'Server error: ${response.statusCode}',
  //         isError: true,
  //       );
  //     }
  //   } catch (e) {
  //     debugPrint('❌ Submission failed: $e');
  //     AppConfig().showSnackBar(
  //       context,
  //       'Submission failed. Please try again.',
  //       isError: true,
  //     );
  //   } finally {
  //     _setLoading(false, type: LoadingType.faqSubmit);
  //   }
  // }

  // Future<void> submitAnswers(
  //     BuildContext context,
  //     Map<String, dynamic> data,
  //     List<AnsweredQuestion> answeredQuestions, {
  //       required Categories category,
  //       required Ongoing appointment,
  //       required bool isUpcoming,
  //       required int tapIndex,
  //       UserDetails? userDetails,
  //     }) async {
  //   _setLoading(true, type: LoadingType.faqSubmit);
  //
  //   try {
  //     final uri = Uri.parse(ApiEndpoints.submitAnswers());
  //     final request = http.MultipartRequest('POST', uri);
  //
  //     // Add auth token if needed
  //     final token = NetworkService.getHeaderToken();
  //     if (token != null) {
  //       request.headers['Authorization'] = token;
  //     }
  //
  //     // Add normal fields
  //     request.fields['appointment_id'] = data['appointment_id'].toString();
  //     request.fields['client_id'] = data['client_id'].toString();
  //     request.fields['auditor_id'] = data['auditor_id'].toString();
  //
  //     final submissions = data['submissions'] as List<dynamic>;
  //
  //     for (int i = 0; i < submissions.length; i++) {
  //       final submission = submissions[i] as Map<String, dynamic>;
  //
  //       request.fields['submissions[$i][checklist_category_id]'] =
  //           submission['checklist_category_id'].toString();
  //       request.fields['submissions[$i][checklist_sub_category_id]'] =
  //           submission['checklist_sub_category_id'].toString();
  //       request.fields['submissions[$i][weightage]'] =
  //           submission['weightage'].toString();
  //
  //       final responses = submission['responses'] as List<dynamic>;
  //
  //       for (int j = 0; j < responses.length; j++) {
  //         final response = responses[j] as Map<String, dynamic>;
  //
  //         // Add response fields except 'file'
  //         response.forEach((key, value) {
  //           if (key != 'file') {
  //             request.fields['submissions[$i][responses][$j][$key]'] =
  //                 value?.toString() ?? '';
  //           }
  //         });
  //
  //         // Handle file upload
  //         final fileValue = response['file'];
  //         if (fileValue != null && fileValue.isNotEmpty) {
  //           if (fileValue is String &&
  //               (fileValue.startsWith('/9j/') ||
  //                   fileValue.startsWith('data:image'))) {
  //             // Base64 encoded image string
  //             try {
  //               final base64Str = fileValue.contains(',')
  //                   ? fileValue.split(',').last
  //                   : fileValue;
  //               Uint8List bytes = base64Decode(base64Str);
  //
  //               final multipartFile = http.MultipartFile.fromBytes(
  //                 'submissions[$i][responses][$j][file]',
  //                 bytes,
  //                 filename: 'image_${i}_$j.jpg',
  //               );
  //               request.files.add(multipartFile);
  //               debugPrint(
  //                   '✅ Base64 image uploaded for submission $i response $j');
  //             } catch (e) {
  //               debugPrint('❌ Failed to decode base64 file: $e');
  //             }
  //           } else {
  //             // Treat as file path
  //             final file = File(fileValue);
  //             final exists = await file.exists();
  //             if (exists) {
  //               final bytes = await file.readAsBytes();
  //               final filename =
  //                   file.path.split(Platform.pathSeparator).last;
  //
  //               final multipartFile = http.MultipartFile.fromBytes(
  //                 'submissions[$i][responses][$j][file]',
  //                 bytes,
  //                 filename: filename,
  //               );
  //
  //               request.files.add(multipartFile);
  //               debugPrint('✅ File path uploaded: $filename');
  //             } else {
  //               debugPrint('⚠️ File not found: $fileValue');
  //             }
  //           }
  //         }
  //       }
  //     }
  //
  //     // Send request
  //     final streamedResponse = await request.send();
  //     final response = await http.Response.fromStream(streamedResponse);
  //
  //     debugPrint('📡 Status Code: ${response.statusCode}');
  //     debugPrint('📡 Raw Response: ${response.body}');
  //
  //     if (response.statusCode == 201) {
  //       try {
  //         final result = jsonDecode(response.body);
  //         final model = SendAnsSuccessModel.fromJson(result);
  //
  //         if (model.status == true) {
  //           AppConfig().showSnackBar(context, model.message ?? '',
  //               isError: false);
  //
  //           Navigator.push(
  //             context,
  //             MaterialPageRoute(
  //               builder: (context) => SubCategoriesScreen(
  //                 category: category,
  //                 appointment: appointment,
  //                 isUpcoming: isUpcoming,
  //                 tapIndex: tapIndex,
  //                 userDetails: userDetails,
  //               ),
  //             ),
  //           );
  //         } else {
  //           AppConfig().showSnackBar(context, model.message ?? 'Unknown error',
  //               isError: true);
  //         }
  //       } catch (e) {
  //         debugPrint('❌ JSON parse failed: $e');
  //         AppConfig().showSnackBar(context, 'Invalid server response',
  //             isError: true);
  //       }
  //     } else {
  //       AppConfig().showSnackBar(
  //         context,
  //         'Server error: ${response.statusCode}',
  //         isError: true,
  //       );
  //     }
  //   } catch (e) {
  //     debugPrint('❌ Submission failed: $e');
  //     AppConfig().showSnackBar(
  //       context,
  //       'Submission failed. Please try again.',
  //       isError: true,
  //     );
  //   } finally {
  //     _setLoading(false, type: LoadingType.faqSubmit);
  //   }
  // }

  List<CompletedAnswers> completedAnswers = [];

  Future<void> fetchCompletedAnswers(
      BuildContext context, String options, int appointmentId) async {
    completedAnswers = [];
    _setLoading(true, type: LoadingType.getAns);

    try {
      final data = await NetworkService.get(
        ApiEndpoints.getCompletedAnswers(options, appointmentId),
      );

      if (data['success'] == true) {
        final model = CompletedAnswersModel.fromJson(data);
        completedAnswers = model.data ?? [];
      } else {
        completedAnswers = [];
      }
    } catch (e) {
      debugPrint("Error: $e");
      completedAnswers = [];
    } finally {
      _setLoading(false, type: LoadingType.getAns);
    }
  }

  void _setLoading(bool value, {required LoadingType type}) {
    switch (type) {
      case LoadingType.appointments:
        isAppointmentsLoading = value;
        break;
      case LoadingType.categories:
        isLoading = value;
        break;
      case LoadingType.getReports:
        reportsLoading = value;
        break;
      case LoadingType.submitReports:
        submitReports = value;
        break;
      case LoadingType.getSample:
        getSampleReportsLoading = value;
        break;
      case LoadingType.sub:
        isSubCatLoading = value;
        break;
      case LoadingType.faq:
        isFaqLoading = value;
        break;
      case LoadingType.faqSubmit:
        isSubmitting = value;
        break;
      case LoadingType.getAns:
        isAnswersLoading = value;
        break;
      case LoadingType.completeAudit:
        isComplete = value;
        break;
    }
    notifyListeners();
  }
}
