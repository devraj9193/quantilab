import 'package:flutter/material.dart';
import 'package:flutter_sizer/flutter_sizer.dart';
import 'package:provider/provider.dart';

import '../../controllers/models/corrective_actions_model/corrective_actions_appointments_model.dart';
import '../../controllers/models/corrective_actions_model/corrective_actions_categories_model.dart';
import '../../controllers/models/corrective_actions_model/corrective_actions_questions_model.dart';
import '../../controllers/models/corrective_actions_model/corrective_actions_sub_categories_model.dart';
import '../../controllers/providers/corrective_actions_provider.dart';
import '../../utils/app_config.dart';
import '../../utils/constants.dart';
import '../../utils/logged_in_member_local_storage.dart';
import '../../widgets/app_bar_widgets/common_app_bar_widget.dart';
import '../../widgets/common_empty_state.dart';
import '../../widgets/loading_indicator.dart';
import 'widgets/corrective_actions_popup.dart';

class CorrectiveActionsQuestionsScreen extends StatefulWidget {
  final NcAppointments appointment;
  final Categories category;
  final Subcategories subCategory;

  const CorrectiveActionsQuestionsScreen({
    super.key,
    required this.appointment,
    required this.category,
    required this.subCategory,
  });

  @override
  State<CorrectiveActionsQuestionsScreen> createState() =>
      _CorrectiveActionsQuestionsScreenState();
}

class _CorrectiveActionsQuestionsScreenState
    extends State<CorrectiveActionsQuestionsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider =
          Provider.of<CorrectiveActionsProvider>(context, listen: false);

      final subCategoryId = widget.subCategory.id;
      final appointmentId = widget.appointment.id;

      if (subCategoryId == null || appointmentId == null) {
        return;
      }

      provider.fetchQuestions(context, subCategoryId, appointmentId);
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xffF7F8FC),
      body: Column(
        children: [
          CommonAppBar(
            title: widget.appointment.client?.name ?? '',
            subtitle:
                '${widget.category.name} • ${widget.subCategory.name} • Questions',
            onBack: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: Consumer<CorrectiveActionsProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading(LoadingType.questions)) {
                  return const Center(child: LoadingIndicator());
                }

                if (provider.questions.isEmpty) {
                  return const CommonEmptyState(
                      icon: Icons.quiz_outlined,
                      title: 'No Questions',
                      subText:
                          'No questions are available for this sub category.');
                }

                if (_animationController.status == AnimationStatus.dismissed) {
                  _animationController.forward();
                }

                return _buildQuestionList(provider);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionList(CorrectiveActionsProvider provider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          padding: EdgeInsets.symmetric(
              horizontal: constraints.maxWidth > 1000 ? 4.w : 2.w,
              vertical: 2.5.h),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: provider.questions.length,
                itemBuilder: (context, index) {
                  return _buildQuestionCard(provider.questions[index], index);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildQuestionCard(SubcategoriesQuestions question, int index) {
    final animation = CurvedAnimation(
        parent: _animationController,
        curve: Interval((index * 0.06).clamp(0.0, 0.75), 1.0,
            curve: Curves.easeOutCubic));

    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        return Opacity(
          opacity: animation.value,
          child: Transform.translate(
              offset: Offset(0, 25 * (1 - animation.value)), child: child),
        );
      },
      child: _QuestionCard(
        question: question,
        index: index,
        onApprove: () {
          _openActionPopup(question, CorrectiveActionType.approve);
        },
        onReject: () {
          _openActionPopup(question, CorrectiveActionType.reject);
        },
        onSubmitCa: () {
          _openActionPopup(question, CorrectiveActionType.submitCa);
        },
      ),
    );
  }

  Future<void> _openActionPopup(
      SubcategoriesQuestions question, CorrectiveActionType type) async {
    if (widget.appointment.id == null ||
        widget.category.id == null ||
        widget.subCategory.id == null ||
        question.id == null) {
      AppConfig()
          .showSnackBar(context, 'Required details are missing', isError: true);
      return;
    }

    int? submissionId;

    final submissions = question.ncSubmissions;

    if (submissions != null && submissions.isNotEmpty) {
      // Take the latest/available submission
      submissionId = submissions.last.id;
    }

    await CorrectiveActionActionPopup.show(
      context: context,
      type: type,
      question: question.question ?? 'No question available',

      appointmentId: widget.appointment.id!,
      checklistCategoryId: widget.category.id!,
      checklistSubCategoryId: widget.subCategory.id!,
      questionId: question.id!,

      // Required for Approve / Reject
      submissionId: submissionId,
    );
  }
}

class _QuestionCard extends StatefulWidget {
  final SubcategoriesQuestions question;
  final int index;

  final VoidCallback onApprove;
  final VoidCallback onReject;
  final VoidCallback onSubmitCa;

  const _QuestionCard({
    required this.question,
    required this.index,
    required this.onApprove,
    required this.onReject,
    required this.onSubmitCa,
  });

  @override
  State<_QuestionCard> createState() => _QuestionCardState();
}

class _QuestionCardState extends State<_QuestionCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final question = widget.question;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() {
          _isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _isHovered = false;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        margin: EdgeInsets.only(bottom: 1.5.h),
        transform: Matrix4.translationValues(
          0,
          _isHovered ? -3 : 0,
          0,
        ),
        decoration: BoxDecoration(
          color: gWhiteColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: _isHovered
                ? primaryColor.withValues(alpha: 0.35)
                : Colors.grey.shade200,
          ),
          boxShadow: [
            BoxShadow(
              color: primaryColor.withValues(
                alpha: _isHovered ? 0.10 : 0.035,
              ),
              blurRadius: _isHovered ? 20 : 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.all(1.4.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildQuestionHeader(question),
              SizedBox(height: 1.2.h),
              _buildQuestionText(question),
              SizedBox(height: 1.2.h),
              _buildQuestionInfo(question),
              if (question.auditResponse != null) ...[
                SizedBox(height: 1.2.h),
                _buildAuditResponse(question.auditResponse!),
              ],
              if (question.ncSubmissions?.isNotEmpty == true) ...[
                SizedBox(height: 1.2.h),
                _buildSubmissionInfo(question),
                const SizedBox(height: 18),
                _buildActionButtons(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionHeader(SubcategoriesQuestions question) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                primaryColor.withValues(alpha: 0.18),
                primaryColor.withValues(alpha: 0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Center(
            child: Text(
              '${widget.index + 1}',
              style: TextStyle(
                fontSize: 13.dp,
                fontWeight: FontWeight.w800,
                color: primaryColor,
              ),
            ),
          ),
        ),
        SizedBox(width: 1.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Question ${widget.index + 1}',
                style: TextStyle(
                  fontSize: 9.dp,
                  color: Colors.grey.shade500,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 0.3.h),
              Text(
                question.questionTypeName ?? 'Question',
                style: TextStyle(
                  fontSize: 10.dp,
                  color: primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (question.weightage != null &&
            question.weightage!.isNotEmpty &&
            question.weightage != 'null')
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 0.8.w,
              vertical: 0.6.h,
            ),
            decoration: BoxDecoration(
              color: Colors.amber.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.star_outline_rounded,
                  size: 13.dp,
                  color: Colors.orange.shade700,
                ),
                SizedBox(width: 0.3.w),
                Text(
                  '${question.weightage}',
                  style: TextStyle(
                    fontSize: 8.5.dp,
                    fontWeight: FontWeight.w700,
                    color: Colors.orange.shade700,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildQuestionText(SubcategoriesQuestions question) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(1.2.w),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        question.question ?? 'No question available',
        style: TextStyle(
          fontSize: 11.dp,
          height: 1.5,
          fontWeight: FontWeight.w600,
          color: gBlackColor,
        ),
      ),
    );
  }

  Widget _buildQuestionInfo(SubcategoriesQuestions question) {
    return Row(
      children: [
        Expanded(
          child: _buildInfoChip(
            Icons.track_changes_outlined,
            'TPP',
            question.tpp ?? 'N/A',
          ),
        ),
        SizedBox(width: 0.8.w),
        Expanded(
          child: _buildInfoChip(
            Icons.flag_outlined,
            'NC Status',
            _formatStatus(question.ncStatus),
          ),
        ),
        SizedBox(width: 0.8.w),
        Expanded(
          child: _buildInfoChip(
            Icons.info_outline,
            'Status',
            _formatStatus(question.status),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoChip(IconData icon, String title, String value) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 0.8.w,
        vertical: 0.9.h,
      ),
      decoration: BoxDecoration(
        color: gWhiteColor,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 14.dp,
            color: primaryColor,
          ),
          SizedBox(width: 0.5.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 7.5.dp,
                    color: Colors.grey.shade500,
                  ),
                ),
                SizedBox(height: 0.2.h),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 8.5.dp,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuditResponse(AuditResponse response) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(1.1.w),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.045),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.green.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.fact_check_outlined,
                size: 16.dp,
                color: Colors.green.shade700,
              ),
              SizedBox(width: 0.5.w),
              Text(
                'Audit Response',
                style: TextStyle(
                  fontSize: 9.5.dp,
                  fontWeight: FontWeight.w700,
                  color: Colors.green.shade700,
                ),
              ),
            ],
          ),
          SizedBox(height: 0.8.h),
          Row(
            children: [
              Expanded(
                child: _responseItem(
                  'Answer',
                  response.answer,
                ),
              ),
              Expanded(
                child: _responseItem(
                  'Comment',
                  response.comment,
                ),
              ),
              Expanded(
                child: _responseItem(
                  'Earned Points',
                  response.earnedPoints,
                ),
              ),
              Expanded(
                child: _responseItem(
                  'Status',
                  response.status,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _responseItem(String title, String? value) {
    return Padding(
      padding: EdgeInsets.only(right: 1.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 7.5.dp,
              color: Colors.grey.shade500,
            ),
          ),
          SizedBox(height: 0.2.h),
          Text(
            value == null || value == 'null' || value.isEmpty ? 'N/A' : value,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 8.5.dp,
              fontWeight: FontWeight.w600,
              color: gBlackColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmissionInfo(SubcategoriesQuestions question) {
    final submissions = question.ncSubmissions!;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(1.1.w),
      decoration: BoxDecoration(
        color: Colors.orange.withValues(alpha: 0.045),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.orange.withValues(alpha: 0.12),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.upload_file_outlined,
            size: 17.dp,
            color: Colors.orange.shade700,
          ),
          SizedBox(width: 0.5.w),
          Text(
            'NC Submissions',
            style: TextStyle(
              fontSize: 9.dp,
              fontWeight: FontWeight.w700,
              color: Colors.orange.shade700,
            ),
          ),
          const Spacer(),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: 0.8.w,
              vertical: 0.5.h,
            ),
            decoration: BoxDecoration(
              color: Colors.orange.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${submissions.length}',
              style: TextStyle(
                fontSize: 8.5.dp,
                fontWeight: FontWeight.w700,
                color: Colors.orange.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatStatus(String? value) {
    if (value == null || value.isEmpty || value == 'null') {
      return 'N/A';
    }

    return value
        .replaceAll('_', ' ')
        .split(' ')
        .map((word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  Widget _buildActionButtons() {
    final isAdmin = LoggedInMemberLocalStorage.isAdmin;

    final isClient = LoggedInMemberLocalStorage.isClient;

    if (isAdmin) {
      return Row(
        children: [
          Expanded(
            child: _buildActionButton(
              label: 'Approve',
              icon: Icons.check_circle_outline_rounded,
              color: Colors.green.shade600,
              backgroundColor: Colors.green.withValues(alpha: 0.08),
              onTap: widget.onApprove,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildActionButton(
              label: 'Reject',
              icon: Icons.cancel_outlined,
              color: Colors.red.shade600,
              backgroundColor: Colors.red.withValues(alpha: 0.07),
              onTap: widget.onReject,
            ),
          ),
        ],
      );
    }

    if (isClient) {
      return Align(
        alignment: Alignment.centerRight,
        child: _buildActionButton(
          label: 'Submit CA',
          icon: Icons.upload_file_outlined,
          color: primaryColor,
          backgroundColor: primaryColor.withValues(alpha: 0.08),
          onTap: widget.onSubmitCa,
        ),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required Color color,
    required Color backgroundColor,
    required VoidCallback onTap,
  }) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: color.withValues(alpha: 0.18),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: color,
                size: 17,
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  fontSize: 9.5.dp,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
