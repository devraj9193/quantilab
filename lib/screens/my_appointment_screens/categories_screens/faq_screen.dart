import 'dart:html' as html; // ✅ only works on Flutter Web
import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../../controllers/models/auth_models/login_model.dart';
import '../../../controllers/models/categories_model/categories_model.dart';
import '../../../controllers/models/categories_model/get_answers_model.dart';
import '../../../controllers/models/categories_model/get_appointments_model.dart';
import '../../../controllers/models/categories_model/sub_categories_model.dart';
import '../../../controllers/providers/categories_provider.dart';
import '../../../utils/app_config.dart';
import '../../../utils/constants.dart';
import '../../../utils/internet_checker.dart';
import '../../../utils/permission_utils.dart';
import '../../../utils/responsive_helper.dart';
import '../../../widgets/button_widget.dart';
import '../../../widgets/common_widgets.dart';
import '../widgets/categories_common_widget.dart';
import '../widgets/pie_chart_widget.dart';
import '../widgets/view_image_dialog.dart';

class AnsweredQuestion {
  int? questionId;
  String? answer;
  String? comment;
  String? earnedPoints;
  String? file;
  String? tpp;
  String? status;
  bool isEdited;

  AnsweredQuestion({
    this.questionId,
    this.answer,
    this.comment,
    this.earnedPoints,
    this.file,
    this.tpp,
    this.status,
    this.isEdited = false,
  });

  Map<String, dynamic> toJson() => {
        "question_id": questionId,
        "comment": comment,
        "answer": answer,
        "tpp": tpp,
        "status": status,
        "earned_points": earnedPoints,
      };
}

class FaqScreen extends StatefulWidget {
  final Ongoing appointment;
  final SubCategories subCategories;
  final Categories categories;
  final UserDetails? userDetails;
  final bool isUpcoming;
  final int tapIndex;
  const FaqScreen(
      {super.key,
      required this.subCategories,
      required this.categories,
      required this.appointment,
      this.isUpcoming = false,
      required this.tapIndex,
      this.userDetails});

  @override
  State createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final prefs = AppConfig().preferences;

  List<Answers> answers = [];
  List<Answers> originalAnswers = [];
  List<bool> expandedStates = [];
  bool isEditMode = false;
  bool hasLoadedAnswers = false;

  final List<String> options = ["Complying", "Need Improvement", "NC", "NA"];

  String getUILabel(String value) {
    // debugPrint("Complying Type ID : ${widget.appointment.client?.complyingTypeId}");
    if (widget.appointment.client?.complyingTypeId == "2") {
      switch (value) {
        case "Complying":
          return "Complying";
        case "Need Improvement":
          return "Minor NC";
        case "NC":
          return "Major NC";
        case "NA":
          return "NA";
        default:
          return value;
      }
    }
    return value;
  }

  final Map<int, XFile?> pickedFiles = {};

  bool isAllComplying = false;

  /// Store controllers for each comment field
  final Map<int, TextEditingController> _controllers = {};

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final provider = context.read<CategoriesProvider>();

      fetchFaqs(provider);
    });
  }

  /// ✅ Unique key for storage

  String get storageKey =>
      "draft_${widget.appointment.id}_${widget.categories.id}_${widget.subCategories.id}";

  /// ✅ Save answers to local storage
  /// ✅ Save answers + expandedStates
  Future<void> saveDraft() async {
    final draft = {
      "answers": answers.map((a) {
        return {
          "id": a.id,
          "answer": a.response?.answer ?? "",
          "comment": a.response?.comment ?? "",
          "file": a.response?.file ?? "",
        };
      }).toList(),
      "expanded": expandedStates, // 🔹 Save expanded state
    };

    await prefs?.setString(storageKey, jsonEncode(draft));
  }

  /// ✅ Load draft with expandedStates
  Future<void> loadDraft() async {
    if (!prefs!.containsKey(storageKey)) return;

    final stored = jsonDecode(prefs?.getString(storageKey) ?? "{}");
    final storedAnswers = stored["answers"] as List? ?? [];
    final storedExpanded = stored["expanded"] as List? ?? [];

    for (var item in storedAnswers) {
      final index = answers.indexWhere((a) => a.id == item["id"]);
      if (index != -1) {
        answers[index].response ??= Response();
        answers[index].response!.answer = item["answer"];
        answers[index].response!.comment = item["comment"];
        answers[index].response!.file = item["file"];

        _controllers[index] =
            TextEditingController(text: answers[index].response!.comment ?? "");

      }
    }

    if (storedExpanded.isNotEmpty && storedExpanded.length == answers.length) {
      expandedStates = List<bool>.from(storedExpanded);
    }

    // 🔹 Recalculate isAllComplying after restore
    isAllComplying = answers.isNotEmpty &&
        answers.every((a) => a.response?.answer == "Complying");

    if (!mounted) return;

    setState(() {});
  }

  /// ✅ Clear draft after submit
  Future<void> clearDraft() async {
    await prefs?.remove(storageKey);
  }

  bool isFaqScreenLoading = true;

  Future<void> fetchFaqs(CategoriesProvider provider) async {
    final appointmentId = widget.appointment.id ?? 0;
    final subCategoryId = widget.subCategories.id ?? 0;

    debugPrint("========== FETCH FAQ ==========");
    debugPrint("Appointment ID: $appointmentId");
    debugPrint("Category ID: ${widget.categories.id}");
    debugPrint("SubCategory ID: $subCategoryId");

    final fetchedAnswers = await provider.fetchAnswers(
      context,
      subCategoryId,
      appointmentId,
    );

    if (!mounted) return;

    final newAnswers = fetchedAnswers.map((e) => _cloneAnswer(e)).toList();

    setState(() {
      answers = newAnswers;

      originalAnswers = newAnswers.map((e) => _cloneAnswer(e)).toList();

      expandedStates = answers.map((e) {
        final comment = (e.response?.comment ?? '').trim();
        final file = (e.response?.file ?? '').trim();
        return comment.isNotEmpty || file.isNotEmpty;
      }).toList();

      hasLoadedAnswers = answers.any(
            (a) => a.response?.answer?.isNotEmpty ?? false,
      );

      isAllComplying = answers.isNotEmpty &&
          answers.every((a) => a.response?.answer == "Complying");

      isEditMode = !hasLoadedAnswers;
      isFaqScreenLoading = false;
    });

    // IMPORTANT:
    // Do not call loadDraft() here.
    // API answers must not be overwritten by device-local answers.

    debugPrint("Fetched Answers: ${answers.length}");
    debugPrint("All Complying: $isAllComplying");
    debugPrint("================================");
  }

  Answers _cloneAnswer(Answers original) {
    return Answers(
      id: original.id,
      checklistSubCategoryId: original.checklistSubCategoryId,
      question: original.question,
      tpp: original.tpp,
      questionTypeId: original.questionTypeId,
      questionTypeName: original.questionTypeName,
      status: original.status,
      response: original.response != null
          ? Response(
              answer: getAnswers(original.response?.answer ?? ''),
              comment: original.response?.comment,
              file: original.response?.file,
              tpp: original.response?.tpp,
              earnedPoints: original.response?.earnedPoints,
              status: original.response?.status,
            )
          : Response(),
    );
  }

  bool get allAnswered =>
      answers.every((q) => q.response?.answer?.isNotEmpty ?? false);

  void resetToOriginal() {
    setState(() {
      answers = originalAnswers.map((e) => _cloneAnswer(e)).toList();
      isEditMode = false;
    });
  }

  /// Get or create a controller for each comment field
  TextEditingController _getController(int index, String? initialText) {
    if (!_controllers.containsKey(index)) {
      _controllers[index] = TextEditingController(text: initialText ?? "");
    }
    return _controllers[index]!;
  }

  /// 🔹 When answer/comment/file changes → saveDraft
  void _updateAnswer(int index, String option) {
    setState(() {
      final response = answers[index].response ?? Response();
      response.answer = option;
      response.earnedPoints = getPointsForOption(
        option,
        double.tryParse(answers[index].tpp ?? '') ?? 0.0,
      ).toString();
      response.status = getStatus(option);
      answers[index].response = response;
      expandedStates[index] = (option == "Need Improvement" || option == "NC");
    });
    saveDraft(); // ✅ save locally
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Widget buildEditOrCloseIcon() {
    final isCompleted = widget.appointment.status == "completed";
    final isAdmin = widget.userDetails?.roleId == 1;

    final canShowIcon =
        isCompleted ? isAdmin && hasLoadedAnswers : hasLoadedAnswers;

    // 🔹 If all answered → show Edit/Close icon
    if (!canShowIcon) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            value: isAllComplying,
            onChanged: (value) {
              setState(() {
                isAllComplying = value ?? false;
                if (isAllComplying) {
                  // ✅ Select all as Complying
                  for (var i = 0; i < answers.length; i++) {
                    final ans = answers[i];
                    final response = ans.response ?? Response();
                    response.answer = "Complying";
                    response.earnedPoints = getPointsForOption(
                      "Complying",
                      double.tryParse(ans.tpp ?? '0.0') ?? 0.0,
                    ).toString();
                    response.status = getStatus("Complying");
                    ans.response = response;

                    expandedStates[i] = false; // no expand for Complying
                  }
                } else {
                  // ✅ Deselect all
                  for (var i = 0; i < answers.length; i++) {
                    final ans = answers[i];
                    ans.response?.answer = "";
                    ans.response?.earnedPoints = "";
                    ans.response?.status = "";
                    expandedStates[i] = false;
                  }
                }
              });
              saveDraft(); // 🔹 Save after check/uncheck all
            },
            activeColor: primaryColor,
            hoverColor: primaryColor,
          ),
          Text(
            isAllComplying ? "Uncheck All" : "Check All",
            style: TextStyle(
              color: primaryColor,
              fontFamily: fontMedium,
              fontSize: fontSize12,
            ),
          ),
        ],
      );
    }

    return GestureDetector(
      onTap: () => setState(() => isEditMode = !isEditMode),
      child: Icon(
        isEditMode ? Icons.close : Icons.edit,
        color: primaryColor,
        size: 3.5.h,
      ),
    );
  }

  // Widget buildEditOrCloseIcon() {
  //   final isCompleted = widget.appointment.status == "completed";
  //   final isAdmin = widget.userDetails?.roleId == 1;
  //
  //   // Show icon only if allowed
  //   final canShowIcon =
  //       isCompleted ? isAdmin && hasLoadedAnswers : hasLoadedAnswers;
  //
  //   if (!canShowIcon) return const SizedBox();
  //
  //   return GestureDetector(
  //     onTap: () => setState(() => isEditMode = !isEditMode),
  //     child: Icon(
  //       isEditMode ? Icons.close : Icons.edit,
  //       color: primaryColor,
  //       size: 2.5.h,
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final responsive = ResponsiveHelper(context);

    final readonlyMode = PermissionUtils.isReadonly(widget.userDetails);

    final Map<String, List<Answers>> groupedAnswers = {};
    for (var ans in answers) {
      final key = ans.questionTypeName ?? 'Others';
      if (!groupedAnswers.containsKey(key)) {
        groupedAnswers[key] = [];
      }
      groupedAnswers[key]!.add(ans);
    }

    return Consumer<CategoriesProvider>(builder: (context, provider, _) {
      if (isFaqScreenLoading) {
        return Padding(
          padding:
              EdgeInsets.symmetric(horizontal: responsive.isMobile ? 0 : 28.w),
          child: Center(child: buildThreeBounceIndicator(color: primaryColor)),
        );
      }

      if (answers.isEmpty) {
        return Padding(
          padding:
              EdgeInsets.symmetric(horizontal: responsive.isMobile ? 0 : 28.w),
          child: Center(child: Text("No questions found.")),
        );
      }

      return SingleChildScrollView(
        padding:
            EdgeInsets.symmetric(horizontal: responsive.isMobile ? 5.w : 2.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 1.5.h),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasLoadedAnswers)
                  Expanded(
                    child: PieChartWidget(
                      appointment: widget.appointment,
                      answers: answers,
                      title: widget.subCategories.name.toString(),
                    ),
                  )
                else
                  const SizedBox(), // Empty placeholder when no pie chart

                if (!readonlyMode) buildEditOrCloseIcon(),
              ],
            ),
            ListView(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              children: groupedAnswers.entries.map((entry) {
                final typeName = entry.key;
                final answerList = entry.value;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.only(top: 1.h),
                      child: Text(
                        typeName,
                        style: TextStyle(
                          fontSize: fontSize16,
                          fontFamily: fontMedium,
                          color: primaryColor,
                        ),
                      ),
                    ),
                    Wrap(
                      spacing: 16, // horizontal gap
                      runSpacing: 16, // vertical gap
                      children: answerList.map((answer) {
                        return SizedBox(
                          width: responsive.isMobile ? double.maxFinite : 45.w,
                          child: _buildAnswerCard(
                              answer, responsive, readonlyMode),
                        );
                      }).toList(),
                    ),
                    Divider(color: secondaryColor),
                  ],
                );
              }).toList(),
            ),
            SizedBox(height: 2.h),
            if (!readonlyMode)
              Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: 2.h, left: 5.w, right: 5.w),
                  child:
                  ButtonWidget(
                    text: _isSubmitting ? "SUBMITTING..." : "SUBMIT",
                    onPressed: (!isEditMode ||
                        provider.isSubmitting ||
                        _isSubmitting)
                        ? null
                        : () async {
                      await submitAnswers(provider);
                    },
                    radius: 8,
                    isLoading: provider.isSubmitting || _isSubmitting,
                  ),
                  // ButtonWidget(
                  //   text: "SUBMIT",
                  //   onPressed: (!isEditMode || provider.isSubmitting)
                  //       ? null
                  //       : () async {
                  //           final isOnline = await NetworkUtils.isOnline();
                  //           debugPrint("Is Online : $isOnline");
                  //
                  //           if (isOnline) {
                  //             submitAnswers(provider);
                  //           } else {
                  //             AppConfig().showSnackBar(context,
                  //                 "You're offline, cannot submit checklist",
                  //                 isError: true);
                  //           }
                  //         },
                  //   radius: 8,
                  //   isLoading: provider.isSubmitting,
                  // ),
                ),
              ),
          ],
        ),
      );
    });
  }

// 🔹 This builds a single answer card (same UI for mobile & desktop)
  Widget _buildAnswerCard(
      Answers answer, ResponsiveHelper responsive, bool readonlyMode) {
    final enableChips = (isEditMode || !hasLoadedAnswers) && !readonlyMode;

    final index = answers.indexOf(answer);
    final response = answer.response ?? Response();

    final commentController =
        _getController(index, response.comment ?? ""); // ✅ safe controller

    return Card(
      margin: EdgeInsets.symmetric(vertical: 1.h, horizontal: 1.w),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      elevation: 2,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: responsive.isMobile ? 3.w : 1.w,
          vertical: 1.h,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question + TPP
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    "${index + 1}. ${answer.question ?? ''}",
                    style: TextStyle(
                      fontSize: responsive.isMobile ? fontSize14 : fontSize12,
                      fontFamily: fontBook,
                      color: gBlackColor,
                    ),
                  ),
                ),
                SizedBox(width: 1.w),
                statusWidget("TPP : ", answer.tpp ?? '')
              ],
            ),
            SizedBox(height: 1.h),

            // Choice chips
            Wrap(
              spacing: 10,
              runSpacing: responsive.isMobile ? 0 : 10,
              children: options.map((option) {
                final isSelected = response.answer == option;
                return ChoiceChip(
                  label: Text(
                    getUILabel(option),
                    style: TextStyle(
                      color: isSelected
                          ? (enableChips ? gWhiteColor : gBlackColor)
                          : gBlackColor,
                      fontFamily: isSelected ? fontMedium : fontBook,
                      fontSize: fontSize12,
                    ),
                  ),
                  selected: isSelected,
                  showCheckmark: false,
                  onSelected:
                      enableChips ? (_) => _updateAnswer(index, option) : null,
                  backgroundColor: appointmentTabColor,
                  selectedColor: getOptionColor(option),
                );
              }).toList(),
            ),
            SizedBox(height: 1.h),

            // Comment toggle + points
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                GestureDetector(
                  onTap: enableChips
                      ? () => setState(
                          () => expandedStates[index] = !expandedStates[index])
                      : null,
                  child: Row(
                    children: [
                      Text(
                        expandedStates[index] ? "Hide Comment" : "Add Comment",
                        style: TextStyle(
                          fontSize: fontSize14,
                          fontFamily: fontMedium,
                          color: gHintTextColor,
                        ),
                      ),
                      Icon(
                        expandedStates[index]
                            ? Icons.expand_less
                            : Icons.expand_more,
                        color: Colors.grey,
                      )
                    ],
                  ),
                ),
                if (response.answer != null &&
                    response.answer != "NA" &&
                    response.answer!.isNotEmpty)
                  Row(
                    children: [
                      Icon(
                        getIconForOption(response.answer!),
                        color: getOptionColor(response.answer!),
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        "Points: ${getPointsForOption(response.answer!, double.tryParse(answer.tpp ?? '') ?? 0.0)}",
                        style: TextStyle(
                          fontSize: fontSize12,
                          fontFamily: fontMedium,
                        ),
                      ),
                    ],
                  ),
              ],
            ),

            // Expanded comment section
            if (expandedStates[index])
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(height: 1.h),
                  TextField(
                    enabled: enableChips,
                    controller: commentController,
                    onChanged: (val) {
                      response.comment = val;
                      saveDraft(); // ✅ save when comment changes
                    },
                    decoration: InputDecoration(
                      labelText: "Comment",
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 2,
                  ),
                  SizedBox(height: 1.5.h),
                  Row(
                    children: [
                      SizedBox(
                        height: 4.h,
                        child: ElevatedButton.icon(
                          onPressed:
                          enableChips ? () => pickImage(index) : null,
                          icon: Icon(Icons.camera_alt,
                              color: gWhiteColor, size: 2.h),
                          label: Text(
                            pickedFiles[index] != null || (response.file?.isNotEmpty ?? false)
                                ? "Re-Take"
                                : "Camera",
                            style: TextStyle(
                              color: gWhiteColor,
                              fontFamily: fontMedium,
                              fontSize: fontSize12,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            padding: EdgeInsets.symmetric(
                                horizontal: 2.w, vertical: 0.5.h),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            minimumSize: Size(0, 0),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          ),
                        ),
                      ),
                      SizedBox(width: 2.w),
                      if (response.file != null && response.file!.isNotEmpty)
                        Expanded(
                          child: Row(
                            children: [
                              // File name (click to preview)
                              Expanded(
                                child: GestureDetector(
                                  onTap: () => ViewImageDialog.show(
                                      context, response.file!),
                                  child: Text(
                                    response.file!.split('/').last,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),

                              // Delete button
                              IconButton(
                                icon: Icon(Icons.delete,
                                    color: Colors.red, size: 20),
                                onPressed: () {
                                  setState(() {
                                    response.file =
                                    null; // remove file reference
                                    pickedFiles.remove(
                                        index); // 🔥 remove from picked files
                                  });
                                  saveDraft(); // ✅ update draft after delete
                                },
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Future<void> pickImage(int index) async {
    final picker = ImagePicker();
    final source = await showDialog<ImageSource>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Select Image Source'),
        actions: [
          TextButton.icon(
            icon: const Icon(Icons.photo_camera),
            label: const Text('Camera'),
            onPressed: () => Navigator.pop(context, ImageSource.camera),
          ),
          TextButton.icon(
            icon: const Icon(Icons.photo_library),
            label: const Text('Gallery'),
            onPressed: () => Navigator.pop(context, ImageSource.gallery),
          ),
        ],
      ),
    );

    if (!mounted || source == null) return;

    try {
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      if (!mounted) return;

      if (pickedFile != null) {

        Uint8List bytes = await pickedFile.readAsBytes();

        if (!mounted) return;

        String base64Str = base64Encode(bytes);

        setState(() {
          answers[index].response?.file = base64Str;
          pickedFiles[index] = pickedFile;
        });

        // // ✅ For local usage inside the app
        // setState(() {
        //   answers[index].response?.file = pickedFile.path;
        //   pickedFiles[index] = pickedFile;
        // });
        saveDraft();

        // ✅ If camera, force save to local (Downloads/Photos)
        if (kIsWeb && source == ImageSource.camera) {
          final bytes = await pickedFile.readAsBytes();
          final blob = html.Blob([bytes]);
          final url = html.Url.createObjectUrlFromBlob(blob);

          final anchor = html.AnchorElement(href: url)
            ..setAttribute("download", "captured_image$index.png")
            ..click();

          html.Url.revokeObjectUrl(url);
        }
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image pick failed: $e')),
      );
    }
  }

  bool _isSubmitting = false;


  Future<Uint8List?> _getFileBytesForSubmit(int index) async {
    // CASE 1: Newly selected image
    final pickedFile = pickedFiles[index];

    if (pickedFile != null) {
      final bytes = await pickedFile.readAsBytes();

      if (bytes.isEmpty) {
        throw Exception('Selected image is empty.');
      }

      debugPrint(
        'NEW IMAGE: Question $index | ${bytes.length} bytes',
      );

      return bytes;
    }

    // CASE 2: Existing image from API (URL)
    final existingFile =
        answers[index].response?.file?.trim() ?? '';

    if (existingFile.isEmpty) {
      return null;
    }

    // Handle an existing Base64 data URL
    if (existingFile.startsWith('data:image/')) {
      final commaIndex = existingFile.indexOf(',');

      if (commaIndex == -1) {
        throw Exception('Invalid image data for question $index');
      }

      final bytes = base64Decode(
        existingFile.substring(commaIndex + 1),
      );

      if (bytes.isEmpty) {
        throw Exception('Existing image is empty.');
      }

      return bytes;
    }

    // Handle an existing HTTP/HTTPS image URL
    final uri = Uri.tryParse(existingFile);

    if (uri != null &&
        (uri.scheme == 'http' || uri.scheme == 'https')) {
      debugPrint('DOWNLOADING EXISTING IMAGE: $existingFile');

      final imageResponse = await http
          .get(uri)
          .timeout(const Duration(seconds: 30));

      if (imageResponse.statusCode != 200) {
        throw Exception(
          'Unable to download existing image. '
              'Status: ${imageResponse.statusCode}',
        );
      }

      final bytes = imageResponse.bodyBytes;

      if (bytes.isEmpty) {
        throw Exception('Downloaded image is empty.');
      }

      debugPrint(
        'EXISTING IMAGE CONVERTED: Question $index | ${bytes.length} bytes',
      );

      return bytes;
    }

    throw Exception(
      'Unsupported image format for question $index',
    );
  }

  Future<void> submitAnswers(CategoriesProvider provider) async {
    if (_isSubmitting || provider.isSubmitting) return;

    if (!allAnswered) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please answer all questions.")),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      final isOnline = await NetworkUtils.isOnline();

      if (!isOnline) {
        AppConfig().showSnackBar(
          context,
          "You're offline, cannot submit checklist",
          isError: true,
        );
        return;
      }


      final allResponses = <Map<String, dynamic>>[];

      for (int i = 0; i < answers.length; i++) {
        final current = answers[i];
        final response = current.response ?? Response();

        // Convert both newly selected and existing URL images into bytes.
        final Uint8List? fileBytes =
        await _getFileBytesForSubmit(i);

        allResponses.add({
          "question_id": current.id,
          "answer": response.answer ?? '',
          "comment": response.comment ?? '',
          "tpp": response.answer == "NA" ? "0" : current.tpp,
          "earned_points": getPointsForOption(
            response.answer ?? '',
            double.tryParse(current.tpp ?? '0') ?? 0,
          ).toString(),
          "status": getStatus(response.answer ?? ''),

          // Send bytes for multipart upload.
          // Send empty string when no image exists or was deleted.
          "file": fileBytes ?? '',
        });

        debugPrint(
          'QUESTION ${current.id}: '
              '${fileBytes != null ? "IMAGE ATTACHED (${fileBytes.length} bytes)" : "NO IMAGE"}',
        );
      }

      // final allResponses = <Map<String, dynamic>>[];
      //
      // for (int i = 0; i < answers.length; i++) {
      //   final current = answers[i];
      //   final response = current.response ?? Response();
      //
      //   String fileValue = '';
      //
      //   final pickedFile = pickedFiles[i];
      //
      //   if (pickedFile != null) {
      //     final bytes = await pickedFile.readAsBytes();
      //     fileValue = 'data:${pickedFile.mimeType ?? 'image/jpeg'};base64,${base64Encode(bytes)}';
      //   }
      //
      //   allResponses.add({
      //     "question_id": current.id,
      //     "answer": response.answer ?? '',
      //     "comment": response.comment ?? '',
      //     "tpp": response.answer == "NA" ? "0" : current.tpp,
      //     "earned_points": getPointsForOption(
      //       response.answer ?? '',
      //       double.tryParse(current.tpp ?? '0') ?? 0,
      //     ).toString(),
      //     "status": getStatus(response.answer ?? ''),
      //     "file": fileValue,
      //   });
      // }

      final payload = {
        "appointment_id": widget.appointment.id,
        "client_id": widget.appointment.clientId,
        "auditor_id": widget.appointment.auditorId,
        "submissions": [
          {
            "checklist_category_id": widget.categories.id,
            "checklist_sub_category_id": widget.subCategories.id,
            "weightage": widget.subCategories.weightage,
            "responses": allResponses,
          }
        ],
      };

      debugPrint("========== SUBMIT CHECKLIST ==========");
      debugPrint("Appointment: ${widget.appointment.id}");
      debugPrint("Category: ${widget.categories.id}");
      debugPrint("Subcategory: ${widget.subCategories.id}");
      debugPrint("Questions: ${allResponses.length}");
      debugPrint("New files: ${pickedFiles.length}");
      debugPrint("======================================");

      final success = await provider.submitAnswers(
        context,
        payload,
        [],
        category: widget.categories,
        appointment: widget.appointment,
        isUpcoming: widget.isUpcoming,
        tapIndex: widget.tapIndex,
        userDetails: widget.userDetails,
      );

      if (!mounted) return;

      if (success) {
        await clearDraft();

        pickedFiles.clear();

        // Refresh subcategory API
        await provider.fetchSubCategories(
          context,
          widget.categories.id ?? 0,
          widget.appointment.id ?? 0,
        );

        if (!mounted) return;

        // Refresh FAQ answers API
        await fetchFaqs(provider);

        if (!mounted) return;

        setState(() {
          isEditMode = false;
        });

        debugPrint("Checklist submitted and refreshed successfully");
      }
    } catch (e, stackTrace) {
      debugPrint("SUBMIT ERROR: $e");
      debugPrint("$stackTrace");

      if (mounted) {
        AppConfig().showSnackBar(
          context,
          "Unable to submit checklist. Please try again.",
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }
}
