import 'dart:convert';
import 'dart:typed_data';
import 'package:provider/provider.dart';
import 'package:quantilab_web/widgets/loading_indicator.dart';

import '../../../controllers/providers/corrective_actions_provider.dart';
import '../../../utils/app_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:image_picker/image_picker.dart';

import '../../../utils/constants.dart';

enum CorrectiveActionType { approve, reject, submitCa }

class CorrectiveActionPopupResult {
  final String comment;
  final XFile? file;
  final String? fileBase64;

  const CorrectiveActionPopupResult(
      {required this.comment, this.file, this.fileBase64});
}

class CorrectiveActionActionPopup extends StatefulWidget {
  final CorrectiveActionType type;
  final String question;
  final int appointmentId;
  final int checklistCategoryId;
  final int checklistSubCategoryId;
  final int questionId;
  final int? submissionId;

  const CorrectiveActionActionPopup({
    super.key,
    required this.type,
    required this.question,
    required this.appointmentId,
    required this.checklistCategoryId,
    required this.checklistSubCategoryId,
    required this.questionId,
    this.submissionId,
  });

  static Future<CorrectiveActionPopupResult?> show({
    required BuildContext context,
    required CorrectiveActionType type,
    required String question,
    required int appointmentId,
    required int checklistCategoryId,
    required int checklistSubCategoryId,
    required int questionId,
    int? submissionId,
  }) {
    return showGeneralDialog<CorrectiveActionPopupResult>(
      context: context,
      barrierDismissible: false,
      barrierLabel: 'Corrective Action',
      barrierColor: Colors.black.withValues(alpha: 0.45),
      transitionDuration: const Duration(milliseconds: 350),
      pageBuilder: (dialogContext, animation, secondaryAnimation) {
        return Center(
          child: CorrectiveActionActionPopup(
            type: type,
            question: question,
            appointmentId: appointmentId,
            checklistCategoryId: checklistCategoryId,
            checklistSubCategoryId: checklistSubCategoryId,
            questionId: questionId,
            submissionId: submissionId,
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curvedAnimation = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutBack,
            reverseCurve: Curves.easeIn);

        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: ScaleTransition(scale: curvedAnimation, child: child),
        );
      },
    );
  }

  @override
  State<CorrectiveActionActionPopup> createState() =>
      _CorrectiveActionActionPopupState();
}

class _CorrectiveActionActionPopupState
    extends State<CorrectiveActionActionPopup> {
  late final TextEditingController commentController;

  XFile? selectedFile;
  String? selectedFileBase64;

  bool _isClosing = false;

  @override
  void initState() {
    super.initState();

    commentController = TextEditingController();
  }

  @override
  void dispose() {
    commentController.dispose();
    super.dispose();
  }

  // ------------------------------------------------------------
  // CLOSE POPUP
  // ------------------------------------------------------------

  void _closePopup() {
    if (_isClosing) {
      return;
    }

    _isClosing = true;

    if (!mounted) {
      return;
    }

    Navigator.of(context).pop();
  }

  // ------------------------------------------------------------
  // SUBMIT POPUP RESULT
  // ------------------------------------------------------------
  bool get _isLoading {
    final provider = context.watch<CorrectiveActionsProvider>();

    if (widget.type == CorrectiveActionType.submitCa) {
      return provider.isLoading(LoadingType.submitCA);
    }

    return provider.isLoading(LoadingType.reviewCA);
  }

  Future<void> _submit() async {
    final comment = commentController.text.trim();

    if (comment.isEmpty) {
      AppConfig().showSnackBar(
        context,
        widget.type == CorrectiveActionType.reject
            ? 'Please enter rejection reason'
            : 'Please enter comment',
        isError: true,
      );
      return;
    }

    final provider = context.read<CorrectiveActionsProvider>();

    bool success = false;

    // CLIENT / SUPERVISOR
    if (widget.type == CorrectiveActionType.submitCa) {
      success = await provider.submitNCAuditResponse(
        context: context,
        appointmentId: widget.appointmentId,
        checklistCategoryId: widget.checklistCategoryId,
        checklistSubCategoryId: widget.checklistSubCategoryId,
        questionId: widget.questionId,
        comment: comment,
        file: selectedFile,
      );
    }

    // AUDITOR / ADMIN
    else {
      if (widget.submissionId == null) {
        AppConfig()
            .showSnackBar(context, 'Submission ID is missing', isError: true);
        return;
      }

      final status =
          widget.type == CorrectiveActionType.approve ? 'approved' : 'rejected';

      success = await provider.reviewNCAuditResponse(
        context: context,
        submissionId: widget.submissionId!,
        status: status,
        auditComment: comment,
        appointmentId: widget.appointmentId,
        refreshSubCategoryId: widget.checklistSubCategoryId,
      );
    }

    if (success && mounted) {
      Navigator.of(context).pop();
    }
  }

  // ------------------------------------------------------------
  // BUILD
  // ------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: 500,
        constraints: BoxConstraints(
          maxWidth: 500,
          maxHeight: MediaQuery.of(context).size.height * 0.88,
        ),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.15),
              blurRadius: 35,
              offset: const Offset(0, 15),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildHeader(),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  24,
                  8,
                  24,
                  24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildQuestion(),
                    const SizedBox(height: 20),
                    _buildCommentField(),
                    if (widget.type == CorrectiveActionType.submitCa) ...[
                      const SizedBox(height: 18),
                      _buildAttachmentSection(),
                    ],
                    const SizedBox(height: 25),
                    _buildActionButtons(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // HEADER
  // ------------------------------------------------------------

  Widget _buildHeader() {
    final color = _getColor(widget.type);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(
        24,
        22,
        20,
        20,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.12),
            color.withValues(alpha: 0.03),
          ],
        ),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              _getActionIcon(widget.type),
              color: color,
              size: 23,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getTitle(widget.type),
                  style: TextStyle(
                    fontSize: 14.dp,
                    fontWeight: FontWeight.w800,
                    color: gBlackColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _getSubtitle(widget.type),
                  style: TextStyle(
                    fontSize: 9.dp,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: _closePopup,
            borderRadius: BorderRadius.circular(10),
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.04),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                Icons.close_rounded,
                size: 19,
                color: Colors.grey.shade600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // QUESTION
  // ------------------------------------------------------------

  Widget _buildQuestion() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xffF7F8FC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.help_outline_rounded,
            color: primaryColor,
            size: 19,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              widget.question,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.dp,
                height: 1.45,
                fontWeight: FontWeight.w600,
                color: Colors.grey.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------
  // COMMENT
  // ------------------------------------------------------------

  Widget _buildCommentField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Comment',
          style: TextStyle(
            fontSize: 10.5.dp,
            fontWeight: FontWeight.w700,
            color: gBlackColor,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: commentController,
          maxLines: 4,
          textInputAction: TextInputAction.newline,
          decoration: InputDecoration(
            hintText: _getHint(widget.type),
            hintStyle: TextStyle(
              fontSize: 10.dp,
              color: Colors.grey.shade400,
            ),
            filled: true,
            fillColor: const Color(0xffF7F8FC),
            contentPadding: const EdgeInsets.all(14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: Colors.grey.shade200,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: Colors.grey.shade200,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(
                color: primaryColor,
                width: 1.3,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // ATTACHMENT
  // ------------------------------------------------------------

  Widget _buildAttachmentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Attachment',
          style: TextStyle(
            fontSize: 10.5.dp,
            fontWeight: FontWeight.w700,
            color: gBlackColor,
          ),
        ),
        const SizedBox(height: 8),
        _buildFilePicker(
          context,
          selectedFile,
          () async {
            final pickedFile = await _pickImage(context);

            if (pickedFile == null || !mounted) {
              return;
            }

            try {
              final Uint8List bytes = await pickedFile.readAsBytes();

              final String base64Str = base64Encode(bytes);

              if (!mounted) {
                return;
              }

              setState(() {
                selectedFile = pickedFile;
                selectedFileBase64 = base64Str;
              });
            } catch (e) {
              debugPrint(
                'File read error: $e',
              );
            }
          },
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // FILE PICKER UI
  // ------------------------------------------------------------

  Widget _buildFilePicker(
    BuildContext context,
    XFile? selectedFile,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(
          milliseconds: 200,
        ),
        width: double.infinity,
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: primaryColor.withValues(
            alpha: 0.04,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: primaryColor.withValues(
              alpha: 0.18,
            ),
          ),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: primaryColor.withValues(
                  alpha: 0.10,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                selectedFile == null
                    ? Icons.add_a_photo_outlined
                    : Icons.image_outlined,
                color: primaryColor,
                size: 19,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selectedFile?.name ?? 'Add attachment',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5.dp,
                      fontWeight: FontWeight.w600,
                      color: selectedFile == null
                          ? Colors.grey.shade700
                          : gBlackColor,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    selectedFile == null
                        ? 'Optional • Camera or Gallery'
                        : 'Image selected',
                    style: TextStyle(
                      fontSize: 8.dp,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selectedFile == null
                  ? Icons.add_circle_outline_rounded
                  : Icons.check_circle_outline_rounded,
              color: primaryColor,
              size: 19,
            ),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------
  // IMAGE PICKER
  // ------------------------------------------------------------

  Future<XFile?> _pickImage(
    BuildContext context,
  ) async {
    final picker = ImagePicker();

    final source = await showDialog<ImageSource>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text(
            'Select Image Source',
          ),
          actions: [
            TextButton.icon(
              icon: const Icon(
                Icons.photo_camera,
              ),
              label: const Text(
                'Camera',
              ),
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  ImageSource.camera,
                );
              },
            ),
            TextButton.icon(
              icon: const Icon(
                Icons.photo_library,
              ),
              label: const Text(
                'Gallery',
              ),
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                  ImageSource.gallery,
                );
              },
            ),
          ],
        );
      },
    );

    if (source == null) {
      return null;
    }

    try {
      final pickedFile = await picker.pickImage(
        source: source,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 80,
      );

      return pickedFile;
    } catch (e) {
      debugPrint(
        'Image picker error: $e',
      );

      return null;
    }
  }

  // ------------------------------------------------------------
  // BUTTONS
  // ------------------------------------------------------------

  Widget _buildActionButtons() {
    final color = _getColor(widget.type);

    return Row(
      children: [
        Expanded(
          child: OutlinedButton(
            onPressed: _isLoading ? null : _closePopup,
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.grey.shade700,
              padding: const EdgeInsets.symmetric(
                vertical: 14,
              ),
              side: BorderSide(
                color: Colors.grey.shade300,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'Cancel',
              style: TextStyle(
                fontSize: 10.dp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton(
            onPressed: _isLoading ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: color,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(
                vertical: 14,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? LoadingIndicator()
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _getActionIcon(widget.type),
                        size: 17,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        _getButtonText(widget.type),
                        style: TextStyle(
                          fontSize: 10.dp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }

  // ------------------------------------------------------------
  // COLORS
  // ------------------------------------------------------------

  Color _getColor(
    CorrectiveActionType type,
  ) {
    switch (type) {
      case CorrectiveActionType.approve:
        return Colors.green.shade600;

      case CorrectiveActionType.reject:
        return Colors.red.shade600;

      case CorrectiveActionType.submitCa:
        return primaryColor;
    }
  }

  // ------------------------------------------------------------
  // ICON
  // ------------------------------------------------------------

  IconData _getActionIcon(
    CorrectiveActionType type,
  ) {
    switch (type) {
      case CorrectiveActionType.approve:
        return Icons.check_circle_outline_rounded;

      case CorrectiveActionType.reject:
        return Icons.cancel_outlined;

      case CorrectiveActionType.submitCa:
        return Icons.upload_file_outlined;
    }
  }

  // ------------------------------------------------------------
  // TITLE
  // ------------------------------------------------------------

  String _getTitle(
    CorrectiveActionType type,
  ) {
    switch (type) {
      case CorrectiveActionType.approve:
        return 'Approve Question';

      case CorrectiveActionType.reject:
        return 'Reject Question';

      case CorrectiveActionType.submitCa:
        return 'Submit Corrective Action';
    }
  }

  // ------------------------------------------------------------
  // SUBTITLE
  // ------------------------------------------------------------

  String _getSubtitle(
    CorrectiveActionType type,
  ) {
    switch (type) {
      case CorrectiveActionType.approve:
        return 'Add a comment before approving';

      case CorrectiveActionType.reject:
        return 'Please provide the reason for rejection';

      case CorrectiveActionType.submitCa:
        return 'Add your response and attachment';
    }
  }

  // ------------------------------------------------------------
  // COMMENT HINT
  // ------------------------------------------------------------

  String _getHint(
    CorrectiveActionType type,
  ) {
    switch (type) {
      case CorrectiveActionType.approve:
        return 'Enter approval comment...';

      case CorrectiveActionType.reject:
        return 'Enter rejection reason...';

      case CorrectiveActionType.submitCa:
        return 'Enter corrective action comment...';
    }
  }

  // ------------------------------------------------------------
  // BUTTON TEXT
  // ------------------------------------------------------------

  String _getButtonText(
    CorrectiveActionType type,
  ) {
    switch (type) {
      case CorrectiveActionType.approve:
        return 'Approve';

      case CorrectiveActionType.reject:
        return 'Reject';

      case CorrectiveActionType.submitCa:
        return 'Submit CA';
    }
  }
}
